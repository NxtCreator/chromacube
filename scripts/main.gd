extends Node2D

const TILE := 64
const BIT_N := 1
const BIT_E := 2
const BIT_S := 4
const BIT_W := 8
const BIT_NW := 16
const BIT_NE := 32
const BIT_SE := 64
const BIT_SW := 128

var tex_floor := preload("res://art/floor_clean.png")
var text_floor_coloured := preload("res://art/brick.png")

var levels := [
	[
		"#########",
		"#...#...#",
		"#.#.#.#.#",
		"#.......#",
		"###.#.###",
		"#...#...#",
		"#.#####.#",
		"#...P...#",
		"#########"
	],
	[
		"######",
		"#....##",
		"#......#",
		"##..P..#",
		"##.....#",
		"########"
	],
	[
		"#######",
		"#.....#",
		"#...P.#",
		"#.....#",
		"#..####",
		"#######"
	],
	[
		"#######",
		"#.#.#.#",
		"#...#.#",
		"#..P..#",
		"#...#.#",
		"##....#",
		"#######"
	],
	[
		"##########",
		"#........#",
		"#.P....#.#",
		"#.##.....#",
		"#.######.#",
		"#........#",
		"#.#......#",
		"##########"
	],
]

var current_level := 0

var grid := []
var grid_width: int
var player_start := Vector2i.ZERO
var player_pos := Vector2i.ZERO
var draw_pos := Vector2.ZERO
var moving := false
var floor_count := 0
var coloured := {}
var tween: Tween
var won := true

var tex_background := preload("res://art/background.png")
var border_tex := {}

enum State { START, PLAYING, END }
var state := State.START
var last_cell := Vector2i.ZERO
var slide_dir := Vector2i.ZERO
var level_offset := Vector2.ZERO
var shake_tween : Tween

@onready var start_screen := $StartScreen
@onready var end_screen := $EndScreen

func shake() -> void:
	var t := create_tween()
	for i in 4:
		var jolt := Vector2(randf_range(-6, 6), randf_range(-6, 6))
		t.tween_property(self, "global_position", level_offset + jolt, 0.04)
	t.tween_property(self, "global_position", level_offset, 0.04)

func color_to(target: Vector2i) -> void:
	while last_cell != target:
		last_cell += slide_dir
		coloured[last_cell] = true

func start_game() -> void:
	start_screen.visible = false
	end_screen.visible = false
	current_level = 0
	load_level(current_level)
	state = State.PLAYING

func go_to_start() -> void:
	end_screen.visible = false
	start_screen.visible = true
	state = State.START

func cell(x: int, y: int) -> String:
	if y < 0 or y >= grid.size() or x < 0 or x >= grid[y].size():
		return "#"
	return grid[y][x]

func build_border_tex() -> void:
	var table := {
		1: "side_bar_top", 2: "side_bar_right", 4: "side_bar_bottom", 8: "side_bar_left",
		3: "l_shape_top_right", 6: "l_shape_bottom_right", 12: "l_shape_bottom_left", 9: "l_shape_top_left",
		5: "double_bar_flat", 10: "double_bar_upright",
		7: "open_frame_open_left", 14: "open_frame_open_top", 13: "open_frame_open_right", 11: "open_frame_open_bottom",
		15: "square_ring",
		16: "corner_top_left", 32: "corner_top_right", 64: "corner_bottom_right", 128: "corner_bottom_left",
		48: "corners_pair_top", 96: "corners_pair_right", 192: "corners_pair_bottom", 144: "corners_pair_left",
		240: "four_corners",
		52: "corners_bar_bar_bottom", 104: "corners_bar_bar_left", 146: "corners_bar_bar_right", 193: "corners_bar_bar_top",
		36: "bar_bottom_corner_top_right",
	}
	for mask in table:
		border_tex[mask] = load("res://art/%s.png" % table[mask])

func  border_mask(x: int, y: int) -> int:
	var mask := 0
	var n := is_floor(Vector2i(x, y - 1))
	var e := is_floor(Vector2i(x + 1, y))
	var s := is_floor(Vector2i(x, y + 1))
	var w := is_floor(Vector2i(x - 1, y))
	if n: mask += BIT_N
	if e: mask += BIT_E
	if s: mask += BIT_S
	if w: mask += BIT_W
	if is_floor(Vector2i(x - 1, y - 1)) and not n and not w:
		mask += BIT_NW
	if is_floor(Vector2i(x + 1, y - 1)) and not n and not e:
		mask += BIT_NE
	if is_floor(Vector2i(x + 1, y + 1)) and not s and not e:
		mask += BIT_SE
	if is_floor(Vector2i(x - 1, y + 1)) and not s and not w:
		mask += BIT_SW
	return mask

func touches_floor(x: int, y: int) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			if is_floor(Vector2i(x + dx, y + dy)):
				return true
	return false

func load_level(index: int) -> void:
	grid.clear()
	grid_width = 0
	floor_count = 0
	var level = levels[index]
	for y in level.size():
		var row := []
		for x in level[y].length():
			var c = level[y][x]
			if c == "P":
				player_start = Vector2i(x, y)
				c = "."
			if c == ".":
				floor_count += 1
			row.append(c)
		grid.append(row)
		
	for row in grid:
		grid_width = max(grid_width, row.size())
		
	var screen_size := get_viewport_rect().size
	var level_size := Vector2(widest_row(grid) * TILE, grid.size() * TILE)
	var offset = (screen_size - level_size) / 2
	global_position = offset
	level_offset = offset
	player_pos = player_start
	draw_pos = Vector2(player_start)
	coloured[player_start] = true
	reset_state()

func is_floor(pos: Vector2i) -> bool:
	if pos.y < 0 or pos.y >= grid.size():
		return false
	if pos.x < 0 or pos.x >= grid[pos.y].size():
		return false
	return grid[pos.y][pos.x] == "."

func slide(from: Vector2i, dir: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var pos := from
	while is_floor(pos + dir):
		pos += dir
		path.append(pos)
	return path
	
func reset_state() -> void:
	player_pos = player_start
	draw_pos = player_start
	coloured = {}
	coloured[player_start] = true
	moving = false
	won = false
	if tween:
		tween.kill()
	queue_redraw()

func widest_row(arr: Array) -> int:
	var widest := [].size()
	for row in arr:
		if row.size() > widest:
			widest = row.size()
	return widest

func _ready() -> void:
	load_level(0)
	build_border_tex()


func _draw() -> void:
	for y in range(-1, grid.size() + 1):
		for x in range(-1, grid_width + 1):
			var rect := Rect2(Vector2(x, y) * TILE, Vector2(TILE, TILE))
			if cell(x, y) != ".":
				var mask := border_mask(x, y)
				var tex = tex_background
				if mask != 0:
					tex = border_tex.get(mask)
				draw_texture_rect(tex, rect, false)
			elif cell(x, y) == ".":
				var tex = tex_floor
				if Vector2i(x, y) in coloured:
					tex = text_floor_coloured
				draw_texture_rect(tex, rect, false)
	draw_rect(Rect2(draw_pos * TILE + Vector2(6, 6), Vector2(TILE - 12, TILE - 12)), Color("#866b9c"))
	
func _unhandled_input(event: InputEvent) -> void:
	if state == State.START:
		if event.is_action_pressed("ui_accept"):
			start_game()
		
	if state == State.END:
		if event.is_action_pressed("ui_accept"):
			start_game()
		if event.is_action_pressed("ui_cancel"):
			go_to_start()
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		reset_state()
		return
	if moving: return
	var dir := Vector2i.ZERO
	if event.is_action_pressed("ui_left"):
		dir = Vector2i.LEFT
	elif event.is_action_pressed("ui_right"):
		dir = Vector2i.RIGHT
	elif event.is_action_pressed("ui_up"):
		dir = Vector2i.UP
	elif  event.is_action_pressed("ui_down"):
		dir = Vector2i.DOWN
	if dir == Vector2i.ZERO:
		return
	last_cell = player_pos
	slide_dir = dir
	var path := slide(player_pos, dir)
	if path.is_empty():
		return
	player_pos = path.back()
	moving = true
	tween = create_tween()
	tween.tween_property(self, "draw_pos", Vector2(player_pos), path.size() * 0.1)
	tween.finished.connect(func(): 
		moving = false
		shake()
		color_to(player_pos)
		queue_redraw()
		if coloured.size() == floor_count:
			won = true
			await get_tree().create_timer(1.0).timeout
			if not won:
				return
			if current_level + 1 >= levels.size():
				state = State.END
				end_screen.visible = true
				return
			current_level += 1
			load_level(current_level)
	)

func _process(_delta: float) -> void:
	if moving:
		var cell := Vector2i(draw_pos.round())
		color_to(cell)
		queue_redraw()
