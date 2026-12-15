extends BaseLevel
## Controla a Arena do Duelo Final (Fase 4): confronto entre Olyra e O Prisioneiro.

const COLOR_PLAYER := Color(0.68, 0.85, 1.0, 1.0)
const COLOR_VILLAIN := Color(0.98, 0.38, 0.42, 1.0)

@onready var boss: EnemyBase = $PrisonerBoss


func _on_level_intro() -> void:
	level_goal.visible = false
	level_goal.set_deferred(&"monitoring", false)
	player.set_controls_locked(true)
	touch_controls.set_controls_enabled(false)

	boss.boss_health_changed.connect(hud.update_boss_health)
	boss.boss_defeated.connect(_on_boss_defeated)

	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return

	var intro_lines: Array[Dictionary] = [
		{
			"speaker": "Malakor",
			"color": COLOR_VILLAIN,
			"text": "Sem o disfarce de viajante, veja minha forma real! Você dormiu por séculos, Olyra — este Altar agora é meu!",
		},
		{
			"speaker": "Olyra",
			"color": COLOR_PLAYER,
			"text": "Quando lembrei do meu nome, meus poderes também voltaram! Com a Lança de Luz e o Escudo do Selo, você não vai sair daqui, Malakor!",
		},
	]
	dialogue_ui.start_dialogue(intro_lines)
	await dialogue_ui.dialogue_finished
	if not is_inside_tree():
		return

	hud.show_boss_bar("MALAKOR", boss.health.current_health, boss.health.max_health)
	boss.activate_boss()
	player.unlock_seal_powers()
	player.set_controls_locked(false)
	touch_controls.set_special_powers_visible(true)
	touch_controls.set_controls_enabled(true)


func _on_boss_defeated() -> void:
	if _level_finished:
		return
	_level_finished = true
	player.set_controls_locked(true)
	touch_controls.set_controls_enabled(false)
	hud.hide_boss_bar()
	AudioManager.stop_music()

	await get_tree().create_timer(0.95).timeout
	if not is_inside_tree():
		return

	get_tree().paused = true
	var victory_lines: Array[Dictionary] = [
		{
			"speaker": "Malakor",
			"color": COLOR_VILLAIN,
			"text": "Não... Mesmo depois de séculos, a luz do selo ainda queima... Mas eu sou apenas um dos Cinco... Os outros já sentiram os Faróis caírem...",
		},
		{
			"speaker": "Olyra",
			"color": COLOR_PLAYER,
			"text": "Se eu dormi por tanto tempo... o que aconteceu lá fora? Preciso descobrir quem me colocou para dormir — antes que os outros quatro despertem.",
		},
	]
	dialogue_ui.start_dialogue(victory_lines)
	await dialogue_ui.dialogue_finished
	if not is_inside_tree():
		return

	_show_complete_screen("Vitória! Malakor foi selado!", "Mas os outros quatro prisioneiros ainda aguardam...")
