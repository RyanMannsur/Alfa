extends Area2D
## Projétil sombrio disparado pelo Boss (O Prisioneiro).

const TEX_BOLT := preload("res://assets/vfx/shadow_bolt.png")
const TEX_HIT_SPARK := preload("res://assets/vfx/hit_spark.png")

@export var speed: float = 190.0
@export var damage: int = 1
@export var lifetime: float = 2.6

var direction: Vector2 = Vector2.RIGHT

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	add_to_group(&"enemy_projectiles")
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"fly", TEX_BOLT, 8, 3, 19, 24.0, true)
	sprite.sprite_frames = frames
	sprite.play(&"fly")
	sprite.rotation = direction.angle()
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
		body.apply_damage(damage, global_position.x)
		_spawn_impact()
		queue_free()
	elif body is TileMapLayer or body is StaticBody2D:
		_spawn_impact()
		queue_free()


func block_by_shield() -> void:
	_spawn_impact()
	queue_free()


func _spawn_impact() -> void:
	OneShotVfx.spawn(get_parent(), global_position, TEX_HIT_SPARK, 8, 1, 8, 24.0, false, Vector2(0.7, 0.7))
