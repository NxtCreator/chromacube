extends Node2D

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
var floor_count := 0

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
	print("Floot count: ", floor_count)
	print(grid[7][4])
