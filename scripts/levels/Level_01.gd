extends BaseLevel
## Controla os eventos narrativos da Fase 1: despertar no chão e encontro com o Viajante Encapuzado.

const COLOR_PLAYER := Color(0.68, 0.85, 1.0, 1.0)
const COLOR_GUIDE := Color(0.98, 0.84, 0.45, 1.0)

@onready var story_npc: Node2D = $StoryNPC


func _on_level_intro() -> void:
	touch_controls.set_controls_enabled(false)
	player.set_lying_down(true)

	await get_tree().create_timer(0.45).timeout
	if not is_inside_tree():
		return

	var intro_lines: Array[Dictionary] = [
		{
			"speaker": "Protagonista",
			"color": COLOR_PLAYER,
			"text": "...Minha cabeça... Onde eu estou? Não me lembro de nada...",
		},
		{
			"speaker": "Protagonista",
			"color": COLOR_PLAYER,
			"text": "Essa marca no meu peito está queimando. Preciso encontrar uma saída deste lugar.",
		},
	]
	dialogue_ui.start_dialogue(intro_lines)
	await dialogue_ui.dialogue_finished
	if not is_inside_tree():
		return

	player.stand_up()
	await player.stood_up
	if not is_inside_tree():
		return

	player.set_controls_locked(false)
	touch_controls.set_controls_enabled(true)


func _before_level_complete(on_finished: Callable) -> void:
	story_npc.set_hint_visible(false)
	get_tree().paused = true

	var ending_lines: Array[Dictionary] = [
		{
			"speaker": "Viajante Encapuzado",
			"color": COLOR_GUIDE,
			"text": "Você finalmente despertou... e ainda segura essa lâmina como se soubesse o que fez.",
		},
		{
			"speaker": "Protagonista",
			"color": COLOR_PLAYER,
			"text": "Quem é você?! Que lugar é este, e por que aquelas criaturas me atacaram?",
		},
		{
			"speaker": "Viajante Encapuzado",
			"color": COLOR_GUIDE,
			"text": "Sou apenas outro prisioneiro. A corrupção daqui quer te devorar antes que você encontre a cura.",
		},
		{
			"speaker": "Viajante Encapuzado",
			"color": COLOR_GUIDE,
			"text": "Atravesse o Farol azul. Cada portal purifica essa marca... Vá para as Ruínas. Eu vou logo atrás.",
		},
	]
	dialogue_ui.start_dialogue(ending_lines)
	await dialogue_ui.dialogue_finished
	if not is_inside_tree():
		return

	on_finished.call()
