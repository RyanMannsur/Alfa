extends CanvasLayer
## Overlay exibido ao concluir a fase. Prepara o fluxo para Próxima Fase ou modo Demo.

signal restart_requested
signal menu_requested
signal next_level_requested

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel
@onready var next_button: Button = %NextButton
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	visible = false
	next_button.pressed.connect(func() -> void: next_level_requested.emit())
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	menu_button.pressed.connect(func() -> void: menu_requested.emit())


func show_complete(has_next_level: bool, custom_title: String = "", custom_subtitle: String = "") -> void:
	## Exibe a tela de conclusão ajustando texto e visibilidade do botão Próxima Fase.
	if has_next_level:
		title_label.text = "Fase Concluída!" if custom_title.is_empty() else custom_title
		subtitle_label.text = "Você superou os desafios desta área." if custom_subtitle.is_empty() else custom_subtitle
		next_button.visible = true
		next_button.grab_focus()
	else:
		title_label.text = "Fase Concluída" if custom_title.is_empty() else custom_title
		subtitle_label.text = "Fim de Jogo (Demo) — Novas fases em breve!" if custom_subtitle.is_empty() else custom_subtitle
		next_button.visible = false
		restart_button.grab_focus()

	visible = true
