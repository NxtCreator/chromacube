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

var player_start := Vector2.ZERO

func _ready() -> void:
	for y in level.size():
		var row = level[y]
		for x in row.length():
			var c = row[x]
			if c == "P":
				player_start = Vector2i(x, y)
			print("start: ", player_start)
