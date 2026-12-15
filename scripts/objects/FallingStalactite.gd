extends Node2D
## Estalactite de caverna que treme quando a protagonista passa embaixo e despenca como armadilha.

const TEX_DEATH_POOF := preload("res://assets/vfx/death_poof.png")

@export var damage: int = 1
@export var shake_time: float = 0.40
@export var fall_gravity: float = 820.0
@export var max_fall_speed: float = 440.0
@export var respawn_time: float = 3.2

@onready var anchor: Node2D = $Anchor
@onready var sprite: Sprite2D = $Anchor/Sprite2D
@onready var hazard_area: Area2D = $Anchor/HazardArea
@onready var ground_ray: RayCast2D = $Anchor/GroundRay
@onready var trigger_area: Area2D = $TriggerArea

enum State { HANGING, SHAKING, FALLING, RESPAWNING }

const WARN_TINT := Color(1.0, 0.62, 0.52, 1.0)

var _state: State = State.HANGING
var _timer: float = 0.0
var _fall_speed: float = 0.0


func _ready() -> void:
	hazard_area.body_entered.connect(_on_hazard_body_entered)
	trigger_area.body_entered.connect(_on_trigger_body_entered)


func _physics_process(delta: float) -> void:
	match _state:
		State.HANGING:
			for body in trigger_area.get_overlapping_bodies():
				if body.is_in_group(&"player"):
					_start_shake()
					break

		State.SHAKING:
			_timer -= delta
			anchor.position = Vector2(randf_range(-1.6, 1.6), 0.0)
			if _timer <= 0.0:
				_start_fall()

		State.FALLING:
			_fall_speed = minf(_fall_speed + fall_gravity * delta, max_fall_speed)
			anchor.position.y += _fall_speed * delta
			for body in hazard_area.get_overlapping_bodies():
				if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
					body.apply_damage(damage, global_position.x)
					_shatter()
					return
			ground_ray.force_raycast_update()
			if ground_ray.is_colliding() or anchor.position.y > 320.0:
				_shatter()

		State.RESPAWNING:
			_timer -= delta
			if _timer <= 0.0:
				_respawn()


func _on_trigger_body_entered(body: Node2D) -> void:
	if _state == State.HANGING and body.is_in_group(&"player"):
		_start_shake()


func _on_hazard_body_entered(body: Node2D) -> void:
	if _state != State.FALLING:
		return
	if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
		body.apply_damage(damage, global_position.x)
		_shatter()


func _start_shake() -> void:
	_state = State.SHAKING
	_timer = shake_time
	sprite.modulate = WARN_TINT


func _start_fall() -> void:
	_state = State.FALLING
	_fall_speed = 60.0
	anchor.position.x = 0.0
	sprite.modulate = Color.WHITE
	hazard_area.monitoring = true


func _shatter() -> void:
	if _state == State.RESPAWNING:
		return
	_state = State.RESPAWNING
	_timer = respawn_time
	anchor.visible = false
	hazard_area.set_deferred(&"monitoring", false)
	OneShotVfx.spawn(get_parent(), global_position + anchor.position + Vector2(0, 34), TEX_DEATH_POOF, 8, 2, 13, 22.0, false, Vector2(0.7, 0.7))


func _respawn() -> void:
	_state = State.HANGING
	_fall_speed = 0.0
	anchor.position = Vector2.ZERO
	anchor.scale = Vector2(1.0, 0.2)
	anchor.visible = true
	sprite.modulate = Color.WHITE
	hazard_area.monitoring = false

	var tween := create_tween()
	tween.tween_property(anchor, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
