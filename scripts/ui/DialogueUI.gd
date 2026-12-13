extends CanvasLayer
## Caixa de diálogo modal reutilizável para cenas narrativas, otimizada para toque e teclado.

signal dialogue_finished

@onready var speaker_label: Label = %SpeakerLabel
@onready var text_label: Label = %DialogueLabel
@onready var next_button: Button = %NextButton

var _lines: Array[Dictionary] = []
var _current_index: int = 0
var _is_typing: bool = false
var _char_timer: float = 0.0
var _chars_per_second: float = 48.0


func _ready() -> void:
	visible = false
	next_button.pressed.connect(_advance)


func _process(delta: float) -> void:
	if not visible or not _is_typing:
		return

	_char_timer += delta * _chars_per_second
	var target_chars: int = int(_char_timer)
	var total_chars: int = text_label.get_total_character_count()
	if target_chars >= total_chars:
		text_label.visible_characters = -1
		_is_typing = false
	else:
		text_label.visible_characters = target_chars


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"jump") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_advance()


func start_dialogue(lines: Array[Dictionary]) -> void:
	## Inicia uma sequência de falas ({speaker, text, color?}).
	if lines.is_empty():
		dialogue_finished.emit()
		return

	_lines = lines
	_current_index = 0
	visible = true
	_show_current_line()
	next_button.grab_focus()


func _show_current_line() -> void:
	var entry: Dictionary = _lines[_current_index]
	speaker_label.text = str(entry.get("speaker", "???"))
	speaker_label.add_theme_color_override(
		"font_color",
		entry.get("color", Color(0.95, 0.85, 0.55, 1.0))
	)
	text_label.text = str(entry.get("text", ""))
	text_label.visible_characters = 0
	_char_timer = 0.0
	_is_typing = true
	next_button.text = "Fechar" if _current_index == _lines.size() - 1 else "Continuar >"


func _advance() -> void:
	if _is_typing:
		text_label.visible_characters = -1
		_is_typing = false
		return

	_current_index += 1
	if _current_index >= _lines.size():
		visible = false
		dialogue_finished.emit()
	else:
		_show_current_line()
