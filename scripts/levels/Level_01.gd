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
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Quanto tempo eu dormi?... Não lembro nem do meu próprio nome.",
		},
		{
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Só sinto essa marca queimando no peito e o peso desta lâmina. Preciso sair daqui.",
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
			"text": "Você finalmente acordou. Cuidado: as criaturas daqui atacam qualquer um que chegue perto dos Faróis.",
		},
		{
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Quem é você? Que lugar é este?",
		},
		{
			"speaker": "Viajante Encapuzado",
			"color": COLOR_GUIDE,
			"text": "Só mais um preso tentando sair. Atravesse o Farol azul — ele acalma essa marca no seu peito. Siga pelas Ruínas, eu te encontro lá.",
		},
	]
	dialogue_ui.start_dialogue(ending_lines)
	await dialogue_ui.dialogue_finished
	if not is_inside_tree():
		return

	on_finished.call()
