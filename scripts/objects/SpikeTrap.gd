extends Area2D
## Armadilha de espinhos de obsidiana e cristal no chão das cavernas.

@export var damage: int = 1

@onready var sprite: Sprite2D = $Sprite2D

const SPIKE_PATTERN: Array[String] = [
	"..C............C............C...",
	".CHC..........CHC..........CHC..",
	".CMC..........CMC..........CMC..",
	"OCMMO........OCMMO........OCMMO.",
	"ODMMO...C....ODMMO...C....ODMMO.",
	"ODDDDO.CHC..OODDDDO.CHC..OODDDDO",
	"ODDDDO.CMC..ODDDDDO.CMC..ODDDDDO",
	"ODDDDOOCMMO.ODDDDDOOCMMO.ODDDDDO",
	"ODDDDDODMMO.ODDDDDDODMMO.ODDDDDO",
	"ODDDDDDDDDOOODDDDDDDDDOOODDDDDDO",
	"DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD",
]


func _ready() -> void:
	sprite.texture = _create_spike_texture()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
			body.apply_damage(damage, global_position.x)


func _create_spike_texture() -> ImageTexture:
	var height: int = SPIKE_PATTERN.size()
	var width: int = 32
	var img := Image.create(width, height, false, Image.FORMAT_RGBA8)

	var col_outline := Color(0.08, 0.05, 0.10, 1.0)
	var col_dark := Color(0.18, 0.14, 0.24, 1.0)
	var col_mid := Color(0.68, 0.16, 0.30, 1.0)
	var col_crimson := Color(0.95, 0.28, 0.42, 1.0)
	var col_highlight := Color(1.0, 0.72, 0.78, 1.0)

	for y in range(height):
		var row: String = SPIKE_PATTERN[y]
		for x in range(width):
			var ch: String = row[x] if x < row.length() else "."
			match ch:
				"O":
					img.set_pixel(x, y, col_outline)
				"D":
					img.set_pixel(x, y, col_dark)
				"M":
					img.set_pixel(x, y, col_mid)
				"C":
					img.set_pixel(x, y, col_crimson)
				"H":
					img.set_pixel(x, y, col_highlight)
				_:
					img.set_pixel(x, y, Color(0, 0, 0, 0))

	return ImageTexture.create_from_image(img)
