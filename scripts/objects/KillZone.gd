extends Area2D
## Zona de queda mortal (abismos/buracos).

signal player_fell


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		player_fell.emit()
		if body.has_method(&"fall_into_pit"):
			body.fall_into_pit()
