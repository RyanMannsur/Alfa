extends BaseLevel
## Controla os eventos narrativos da Fase 3: Cavernas do Abismo, armadilhas e a revelação antes do Duelo Final.

const COLOR_PLAYER := Color(0.68, 0.85, 1.0, 1.0)
const COLOR_GUIDE := Color(0.98, 0.84, 0.45, 1.0)
const COLOR_VILLAIN := Color(0.98, 0.38, 0.42, 1.0)

@onready var story_npc: Node2D = $StoryNPC


func _on_level_intro() -> void:
	player.set_controls_locked(true)
	touch_controls.set_controls_enabled(false)

	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return

	var intro_lines: Array[Dictionary] = [
		{
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Cada portal que atravesso deixa a marca mais fria... e o fundo da caverna mais agitado.",
		},
		{
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Algo antigo está despertando lá embaixo.",
		},
	]
	dialogue_ui.start_dialogue(intro_lines)
	await dialogue_ui.dialogue_finished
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
			"text": "Chegamos. Atravesse o último Farol e termine de quebrar o selo!",
		},
		{
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Espere... Esse nome gravado na pedra... Olyra! Eu lembrei de tudo... Eu selei esta prisão!",
		},
		{
			"speaker": "Malakor",
			"color": COLOR_VILLAIN,
			"text": "Finalmente lembrou, Olyra! Mas você dormiu por séculos... Os guardiões apodreceram, e eu — Malakor, o primeiro dos Cinco — esperei você acordar para me soltar!",
		},
		{
			"speaker": "Olyra",
			"color": COLOR_PLAYER,
			"text": "Séculos?! Então eu mesma abri suas correntes... Não importa quanto tempo passou: eu te encontro no Altar e te prendo de novo!",
		},
	]
	dialogue_ui.start_dialogue(ending_lines)
	await dialogue_ui.dialogue_finished
	if not is_inside_tree():
		return

	on_finished.call()
