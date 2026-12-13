extends CanvasLayer
## HUD minimalista exibindo vida da protagonista e nome da fase atual.

@onready var health_label: Label = %HealthLabel
@onready var level_label: Label = %LevelLabel


func set_level_name(level_name: String) -> void:
	level_label.text = level_name


func update_health(current: int, max_health: int) -> void:
	var hearts: String = ""
	for i in range(max_health):
		hearts += "♥ " if i < current else "♡ "
	health_label.text = "VIDA  " + hearts.strip_edges()
