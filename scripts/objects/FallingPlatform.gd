extends AnimatableBody2D
## Plataforma instável que treme ao ser pisada, cai após um breve aviso e reaparece em seguida.

@export var shake_time: float = 0.55
@export var respawn_time: float = 2.4
@export var fall_gravity: float = 540.0

@onready var visuals: Node2D = $Visuals
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var trigger_area: Area2D = $TriggerArea

enum State { IDLE, SHAKING, FALLING, RESPAWNING }

const BASE_TINT := Color(0.96, 0.84, 0.72, 1.0)
const WARN_TINT := Color(1.0, 0.58, 0.45, 1.0)

var _state: State = State.IDLE
var _origin_pos: Vector2 = Vector2.ZERO
var _timer: float = 0.0
var _fall_speed: float = 0.0


func _ready() -> void:
	sync_to_physics = false
	_origin_pos = position
	visuals.modulate = BASE_TINT


func _physics_process(delta: float) -> void:
	match _state:
		State.IDLE:
			for body in trigger_area.get_overlapping_bodies():
				if body.is_in_group(&"player") and body is CharacterBody2D:
					var player_body := body as CharacterBody2D
					if player_body.is_on_floor() and player_body.global_position.y <= global_position.y + 4.0:
						_start_shake()
						break

		State.SHAKING:
			_timer -= delta
			visuals.position = Vector2(randf_range(-1.6, 1.6), randf_range(-0.6, 0.6))
			if _timer <= 0.0:
				_start_fall()

		State.FALLING:
			_timer -= delta
			_fall_speed = minf(_fall_speed + fall_gravity * delta, 420.0)
			position.y += _fall_speed * delta
			visuals.modulate.a = clampf(_timer / 0.45, 0.0, 1.0)
			if _timer <= 0.0:
				_enter_respawn_wait()

		State.RESPAWNING:
			_timer -= delta
			if _timer <= 0.0:
				_respawn()


func _start_shake() -> void:
	_state = State.SHAKING
	_timer = shake_time
	visuals.modulate = WARN_TINT


func _start_fall() -> void:
	_state = State.FALLING
	_timer = 0.45
	_fall_speed = 40.0
	visuals.position = Vector2.ZERO
	collision_shape.set_deferred(&"disabled", true)
	trigger_area.set_deferred(&"monitoring", false)


func _enter_respawn_wait() -> void:
	_state = State.RESPAWNING
	_timer = respawn_time
	visible = false


func _respawn() -> void:
	_state = State.IDLE
	_fall_speed = 0.0
	position = _origin_pos
	visuals.position = Vector2.ZERO
	visuals.modulate = BASE_TINT
	visuals.scale = Vector2(0.85, 0.85)
	visible = true
	collision_shape.set_deferred(&"disabled", false)
	trigger_area.set_deferred(&"monitoring", true)

	var tween := create_tween()
	tween.tween_property(visuals, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
