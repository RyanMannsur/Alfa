extends Node
## Autoload responsável pelo registro de fases, progressão e transições de cena.

const MAIN_MENU_SCENE := "res://scenes/main/MainMenu.tscn"

## Lista ordenada das fases do jogo. Adicione novas fases aqui para escalar o projeto.
const LEVELS: Array[String] = [
	"res://scenes/levels/Level_01.tscn",
	"res://scenes/levels/Level_02.tscn",
	"res://scenes/levels/Level_03.tscn",
	"res://scenes/levels/Level_04.tscn",
]

var current_level_index: int = 0


func start_game() -> void:
	## Inicia o jogo a partir da primeira fase.
	start_level(0)


func start_level(index: int) -> void:
	## Carrega uma fase específica pelo índice no array LEVELS.
	if index < 0 or index >= LEVELS.size():
		push_warning("GameState: índice de fase inválido (%d)." % index)
		return
	current_level_index = index
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVELS[current_level_index])


func restart_current_level() -> void:
	## Reinicia a fase atual mantendo o fluxo de jogo limpo.
	get_tree().paused = false
	get_tree().reload_current_scene()


func has_next_level() -> bool:
	## Retorna verdadeiro se existir uma próxima fase cadastrada após a atual.
	return current_level_index + 1 < LEVELS.size()


func go_to_next_level() -> void:
	## Avança para a próxima fase ou retorna ao menu se não houver mais fases.
	if has_next_level():
		start_level(current_level_index + 1)
	else:
		go_to_main_menu()


func go_to_main_menu() -> void:
	## Volta para o Menu Inicial garantindo o despausamento da árvore.
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
