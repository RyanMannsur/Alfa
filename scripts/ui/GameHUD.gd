extends CanvasLayer
## HUD minimalista exibindo vida da protagonista e nome da fase atual.

const HEART_PATTERN: Array[String] = [
	"..OO...OO..",
	".O##O.O##O.",
	"O#H##O####O",
	"O#H#######O",
	"O#########O",
	".O#######O.",
	"..O#####O..",
	"...O###O...",
	"....O#O....",
	".....O.....",
]

@onready var health_label: Label = %HealthLabel
@onready var hearts_container: HBoxContainer = %HeartsContainer
@onready var level_label: Label = %LevelLabel
@onready var boss_panel: PanelContainer = %BossPanel
@onready var boss_name_label: Label = %BossNameLabel
@onready var boss_health_bar: ProgressBar = %BossHealthBar

var _heart_full_tex: ImageTexture
var _heart_empty_tex: ImageTexture
var _current_health: int = 3
var _max_health: int = 3


func _ready() -> void:
	_ensure_textures()
	health_label.text = "VIDA"
	update_health(_current_health, _max_health)


func set_level_name(level_name: String) -> void:
	level_label.text = level_name


func show_boss_bar(boss_name: String, current: int, max_hp: int) -> void:
	boss_name_label.text = boss_name
	boss_health_bar.max_value = maxf(1.0, float(max_hp))
	boss_health_bar.value = clampf(float(current), 0.0, float(max_hp))
	boss_panel.visible = true


func update_boss_health(current: int, max_hp: int) -> void:
	boss_health_bar.max_value = maxf(1.0, float(max_hp))
	boss_health_bar.value = clampf(float(current), 0.0, float(max_hp))


func hide_boss_bar() -> void:
	boss_panel.visible = false


func update_health(current: int, max_health: int) -> void:
	_current_health = current
	_max_health = max_health
	if not is_node_ready():
		return

	_ensure_textures()
	health_label.text = "VIDA"

	var target_count: int = maxi(0, max_health)
	while hearts_container.get_child_count() < target_count:
		var icon := TextureRect.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(11, 10)
		hearts_container.add_child(icon)

	while hearts_container.get_child_count() > target_count:
		var extra: Node = hearts_container.get_child(hearts_container.get_child_count() - 1)
		hearts_container.remove_child(extra)
		extra.queue_free()

	for i in range(target_count):
		var icon := hearts_container.get_child(i) as TextureRect
		icon.texture = _heart_full_tex if i < current else _heart_empty_tex


func _ensure_textures() -> void:
	if _heart_full_tex != null and _heart_empty_tex != null:
		return
	_heart_full_tex = _create_heart_texture(
		Color(0.32, 0.07, 0.12, 1.0),
		Color(1.0, 0.32, 0.38, 1.0),
		Color(1.0, 0.78, 0.80, 1.0)
	)
	_heart_empty_tex = _create_heart_texture(
		Color(0.45, 0.30, 0.35, 0.85),
		Color(0.08, 0.08, 0.12, 0.55),
		Color(0.08, 0.08, 0.12, 0.55)
	)


func _create_heart_texture(outline: Color, fill: Color, highlight: Color) -> ImageTexture:
	## Gera textura pixel-art de coração em memória para evitar dependência de glifos Unicode de fonte.
	var height: int = HEART_PATTERN.size()
	var width: int = HEART_PATTERN[0].length()
	var img := Image.create(width, height, false, Image.FORMAT_RGBA8)

	for y in range(height):
		var row: String = HEART_PATTERN[y]
		for x in range(width):
			match row[x]:
				"O":
					img.set_pixel(x, y, outline)
				"#":
					img.set_pixel(x, y, fill)
				"H":
					img.set_pixel(x, y, highlight)
				_:
					img.set_pixel(x, y, Color(0, 0, 0, 0))

	return ImageTexture.create_from_image(img)
