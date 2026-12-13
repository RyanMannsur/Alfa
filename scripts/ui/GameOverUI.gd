extends CanvasLayer
## Overlay exibido quando a protagonista perde toda a vida ou cai em um buraco.

signal restart_requested
signal menu_requested

@onready var reason_label: Label = %ReasonLabel
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	visible = false
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	menu_button.pressed.connect(func() -> void: menu_requested.emit())


func show_game_over(reason: String = "Você foi derrotada!") -> void:
	reason_label.text = reason
	visible = true
	restart_button.grab_focus()
