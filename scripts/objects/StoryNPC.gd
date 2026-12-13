extends Node2D
## NPC narrativo estacionário exibido próximo aos portais de fim de fase.

const TEX_HOODED_GUIDE := preload("res://assets/sprites/npcs/hooded_guide_idle.png")

@export var face_left: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hint_label: Label = $HintLabel


func _ready() -> void:
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"idle", TEX_HOODED_GUIDE, 4, 1, 4, 6.0, true)
	sprite.sprite_frames = frames
	sprite.flip_h = face_left
	sprite.play(&"idle")


func set_hint_visible(show_hint: bool) -> void:
	hint_label.visible = show_hint
