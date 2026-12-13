extends Area2D
## Portal/Beacon de fim de fase que dispara a conclusão quando a protagonista entra na área.

signal goal_reached

const TEX_BEACON := preload("res://assets/vfx/waypoint_beacon.png")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _triggered: bool = false


func _ready() -> void:
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"idle", TEX_BEACON, 8, 2, 16, 12.0, true)
	sprite.sprite_frames = frames
	sprite.play(&"idle")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _triggered:
		return
	if body.is_in_group(&"player"):
		_triggered = true
		goal_reached.emit()
