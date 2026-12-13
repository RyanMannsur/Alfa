extends CanvasLayer
## Controles virtuais na tela (TouchScreenButton) para dispositivos móveis.

@onready var left_button: TouchScreenButton = %LeftButton
@onready var right_button: TouchScreenButton = %RightButton
@onready var attack_button: TouchScreenButton = %AttackButton
@onready var jump_button: TouchScreenButton = %JumpButton


func _ready() -> void:
	_setup_button_visual(left_button, Vector2i(52, 52), Color(0.14, 0.18, 0.28, 0.65), Color(0.32, 0.45, 0.68, 0.85))
	_setup_button_visual(right_button, Vector2i(52, 52), Color(0.14, 0.18, 0.28, 0.65), Color(0.32, 0.45, 0.68, 0.85))
	_setup_button_visual(attack_button, Vector2i(54, 54), Color(0.55, 0.18, 0.22, 0.72), Color(0.85, 0.32, 0.34, 0.9))
	_setup_button_visual(jump_button, Vector2i(58, 58), Color(0.18, 0.45, 0.38, 0.72), Color(0.3, 0.72, 0.58, 0.9))


func set_controls_enabled(enabled: bool) -> void:
	## Exibe ou oculta os controles virtuais (ex.: ao abrir overlays de fim de fase).
	visible = enabled


func _setup_button_visual(btn: TouchScreenButton, size: Vector2i, normal_color: Color, pressed_color: Color) -> void:
	btn.texture_normal = _create_circle_texture(size, normal_color, Color(1, 1, 1, 0.45))
	btn.texture_pressed = _create_circle_texture(size, pressed_color, Color(1, 1, 1, 0.9))
	var circle := CircleShape2D.new()
	circle.radius = float(size.x) * 0.52
	btn.shape = circle
	btn.shape_centered = true


func _create_circle_texture(size: Vector2i, fill: Color, border: Color) -> ImageTexture:
	## Gera textura circular leve em memória para evitar dependências de UI em disco.
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var center := Vector2(size.x - 1, size.y - 1) * 0.5
	var radius: float = minf(size.x, size.y) * 0.5 - 1.0

	for y in range(size.y):
		for x in range(size.x):
			var dist: float = Vector2(x, y).distance_to(center)
			if dist <= radius - 2.0:
				img.set_pixel(x, y, fill)
			elif dist <= radius:
				img.set_pixel(x, y, border)
			else:
				img.set_pixel(x, y, Color(0, 0, 0, 0))

	return ImageTexture.create_from_image(img)
