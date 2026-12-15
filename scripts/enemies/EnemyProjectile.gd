extends Area2D
## Projétil disparado por inimigos (ex.: Demon) que causa dano à protagonista ao colidir.

const TEX_HIT_SPARK := preload("res://assets/vfx/hit_spark.png")

@export var speed: float = 165.0
@export var damage: int = 1
@export var lifetime: float = 2.4

var direction: Vector2 = Vector2.RIGHT

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group(&"enemy_projectiles")
	sprite.texture = _create_orb_texture()
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	sprite.rotation += 8.0 * delta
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
	OneShotVfx.spawn(get_parent(), global_position, TEX_HIT_SPARK, 8, 1, 8, 24.0, false, Vector2(0.55, 0.55))


func _create_orb_texture() -> ImageTexture:
	var size: int = 12
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(5.5, 5.5)
	for y in range(size):
		for x in range(size):
			var d: float = Vector2(x, y).distance_to(center)
			if d <= 2.2:
				img.set_pixel(x, y, Color(1.0, 0.92, 0.78, 1.0))
			elif d <= 4.0:
				img.set_pixel(x, y, Color(0.98, 0.28, 0.32, 0.95))
			elif d <= 5.4:
				img.set_pixel(x, y, Color(0.55, 0.1, 0.25, 0.55))
			else:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)
