extends AnimatableBody2D
## Plataforma móvel de pedra para saltos de precisão, sincronizada com a física 2D.

@export var move_offset: Vector2 = Vector2(96.0, 0.0)
@export var travel_time: float = 2.0
@export var pause_time: float = 0.4
@export_range(0.0, 1.0) var start_progress: float = 0.0
@export var one_way: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _start_pos: Vector2 = Vector2.ZERO
var _elapsed: float = 0.0


func _ready() -> void:
	sync_to_physics = true
	_start_pos = position
	collision_shape.one_way_collision = one_way

	var half_cycle: float = maxf(0.1, travel_time) + maxf(0.0, pause_time)
	_elapsed = start_progress * half_cycle * 2.0


func _physics_process(delta: float) -> void:
	if move_offset.is_zero_approx():
		return

	var move_dur: float = maxf(0.1, travel_time)
	var wait_dur: float = maxf(0.0, pause_time)
	var half_cycle: float = move_dur + wait_dur
	var full_cycle: float = half_cycle * 2.0

	_elapsed = fmod(_elapsed + delta, full_cycle)

	var t: float = 0.0
	if _elapsed < move_dur:
		t = _smoothstep(_elapsed / move_dur)
	elif _elapsed < half_cycle:
		t = 1.0
	elif _elapsed < half_cycle + move_dur:
		t = 1.0 - _smoothstep((_elapsed - half_cycle) / move_dur)
	else:
		t = 0.0

	position = _start_pos + move_offset * t


func _smoothstep(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)
