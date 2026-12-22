extends Node2D

const TILE := 48

var level := [
	"#########",
	"#...#...#",
	"#.#.#.#.#",
	"#.......#",
	"###.#.###",
	"#...#...#",
	"#.#####.#",
	"#...P...#",
	"#########"
]

var grid := []
var player_start := Vector2.ZERO
var player_pos := Vector2i.ZERO
var floor_count := 0

func is_floor(pos: Vector2i) -> bool:
	return grid[pos.y][pos.x] == "."

func slide(from: Vector2i, dir: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var pos := from
	while is_floor(pos + dir):
		pos += dir
		path.append(pos)
	return path

func _ready() -> void:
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
		
	var screen_size := get_viewport_rect().size
	var level_size := Vector2(grid[0].size() * TILE, grid.size() * TILE)
	var offset = (screen_size - level_size) / 2
	global_position = offset
	player_pos = player_start
	print(slide(player_start, Vector2i.LEFT))
	#print(is_floor(Vector2i(3, 7)))   # should be true
	#print(is_floor(Vector2i(0, 0)))   # should be false

func _draw() -> void:
	for y in grid.size():
		for x in grid[y].size():
			var colour
			if grid[y][x] == "#":
				colour = Color("#404855")
			elif grid[y][x] == '.':
				colour = Color("#897456")
			draw_rect(Rect2(Vector2(x, y) * TILE, Vector2(TILE, TILE)), colour)
	draw_rect(Rect2(Vector2(player_pos) * TILE + Vector2(6, 6), Vector2(TILE - 12, TILE - 12)), Color("#866b9c"))

func _unhandled_input(event: InputEvent) -> void:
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
	var path := slide(player_pos, dir)
	if path.is_empty():
		return
	player_pos = path.back()
	queue_redraw()
