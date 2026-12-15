class_name BaseLevel
extends Node2D
## Estrutura base reutilizável para todas as fases (conecta Player, HUD, Touch, Diálogo, Meta e GameOver).

@export var level_display_name: String = "FASE 1"

@onready var player: CharacterBody2D = $Player
@onready var level_goal: Area2D = $LevelGoal
@onready var kill_zone: Area2D = $KillZone
@onready var hud: CanvasLayer = $GameHUD
@onready var touch_controls: CanvasLayer = $TouchControls
@onready var dialogue_ui: CanvasLayer = $DialogueUI
@onready var level_complete_ui: CanvasLayer = $LevelCompleteUI
@onready var game_over_ui: CanvasLayer = $GameOverUI

var _level_finished: bool = false
var _fell_into_pit: bool = false


func _ready() -> void:
	AudioManager.play_level_music(GameState.current_level_index)
	hud.set_level_name(level_display_name)
	player.health_changed.connect(hud.update_health)
	player.died.connect(_on_player_died)
	player.power_cooldown_updated.connect(touch_controls.update_power_states)
	hud.update_health(player.health.current_health, player.health.max_health)

	level_goal.goal_reached.connect(_on_goal_reached)
	kill_zone.player_fell.connect(_on_player_fell)

	level_complete_ui.restart_requested.connect(_on_restart_requested)
	level_complete_ui.menu_requested.connect(_on_menu_requested)
	level_complete_ui.next_level_requested.connect(_on_next_level_requested)

	game_over_ui.restart_requested.connect(_on_restart_requested)
	game_over_ui.menu_requested.connect(_on_menu_requested)

	_on_level_intro()


func _on_level_intro() -> void:
	## Ponto de extensão para cenas de abertura em fases específicas.
	pass


func _before_level_complete(on_finished: Callable) -> void:
	## Ponto de extensão para diálogos de encerramento antes de exibir o resumo da fase.
	on_finished.call()


func _on_player_fell() -> void:
	_fell_into_pit = true


func _on_player_died() -> void:
	if _level_finished:
		return
	_level_finished = true
	touch_controls.set_controls_enabled(false)
	AudioManager.play_game_over()
	var reason: String = "Você caiu no abismo!" if _fell_into_pit else "Sua vida chegou a zero!"
	get_tree().paused = true
	game_over_ui.show_game_over(reason)


func _on_goal_reached() -> void:
	if _level_finished:
		return
	_level_finished = true
	player.set_controls_locked(true)
	touch_controls.set_controls_enabled(false)
	_before_level_complete(_show_complete_screen)


func _show_complete_screen(custom_title: String = "", custom_subtitle: String = "") -> void:
	AudioManager.play_level_complete()
	get_tree().paused = true
	level_complete_ui.show_complete(GameState.has_next_level(), custom_title, custom_subtitle)


func _on_restart_requested() -> void:
	GameState.restart_current_level()


func _on_menu_requested() -> void:
	GameState.go_to_main_menu()


func _on_next_level_requested() -> void:
	GameState.go_to_next_level()
