extends BaseLevel
## Controla os eventos narrativos da Fase 2: reconhecimento das Ruínas Esquecidas e manipulação do Viajante.

const COLOR_PLAYER := Color(0.68, 0.85, 1.0, 1.0)
const COLOR_GUIDE := Color(0.98, 0.84, 0.45, 1.0)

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
			"text": "O Farol aliviou a dor... Mas essas estátuas antigas carregam o mesmo símbolo da minha adaga.",
		},
		{
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Tudo aqui parece em ruínas há eras. Preciso alcançar o próximo Farol.",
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
			"speaker": "???",
			"color": COLOR_PLAYER,
			"text": "Essas criaturas ficaram furiosas perto do portal. Parece que tentam me impedir de passar.",
		},
		{
			"speaker": "Viajante Encapuzado",
			"color": COLOR_GUIDE,
			"text": "Elas guardam os selos há muito tempo — atacam qualquer um que tente abrir os portais.",
		},
		{
			"speaker": "Viajante Encapuzado",
			"color": COLOR_GUIDE,
			"text": "Só falta um Farol, no fundo das Cavernas do Abismo. Quando o último selo abrir, tudo vai fazer sentido.",
		},
	]
	dialogue_ui.start_dialogue(ending_lines)
	await dialogue_ui.dialogue_finished
	if not is_inside_tree():
		return

	on_finished.call()
