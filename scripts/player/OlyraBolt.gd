extends Area2D
## Lança de luz do selo disparada à distância por Olyra na batalha final.

const TEX_FLIGHT := preload("res://assets/vfx/holy_lance_flight.png")
const TEX_IMPACT := preload("res://assets/vfx/holy_lance_impact.png")

@export var speed: float = 290.0
@export var damage: int = 1
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"fly", TEX_FLIGHT, 8, 1, 8, 22.0, true)
	sprite.sprite_frames = frames
	sprite.play(&"fly")
	sprite.flip_h = (direction.x < 0.0)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method(&"take_hit"):
		body.take_hit(damage, global_position.x)
		_spawn_impact()
		queue_free()
	elif body is TileMapLayer or body is StaticBody2D:
		_spawn_impact()
		queue_free()


func _spawn_impact() -> void:
	OneShotVfx.spawn(get_parent(), global_position, TEX_IMPACT, 8, 3, 17, 26.0, direction.x < 0.0, Vector2(0.55, 0.55))
