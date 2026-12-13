extends Control
## Tela inicial otimizada para dispositivos móveis com botão Jogar.

@onready var play_button: Button = %PlayButton


func _ready() -> void:
	AudioManager.play_menu_music()
	play_button.pressed.connect(_on_play_pressed)
	play_button.grab_focus()


func _on_play_pressed() -> void:
	AudioManager.play_game_start()
	GameState.start_game()
