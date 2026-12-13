extends EnemyBase
## Inimigo patrulheiro (Blood Monster) que patrulha plataformas e realiza investida com ataque ao avistar a protagonista.

const TEX_IDLE := preload("res://assets/sprites/enemies/blood_monster/idle.png")
const TEX_WALK := preload("res://assets/sprites/enemies/blood_monster/walk.png")
const TEX_ATTACK := preload("res://assets/sprites/enemies/blood_monster/attack_01.png")
const TEX_HURT := preload("res://assets/sprites/enemies/blood_monster/hurt.png")
const TEX_DEATH := preload("res://assets/sprites/enemies/blood_monster/death.png")

@export var lunge_trigger_range: float = 72.0
@export var lunge_speed: float = 148.0
@export var lunge_cooldown: float = 1.4

@onready var attack_pivot: Node2D = $AttackPivot
@onready var attack_hitbox: Area2D = $AttackPivot/AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackPivot/AttackHitbox/CollisionShape2D

enum State { PATROL, WINDUP, LUNGE }

var _state: State = State.PATROL
var _state_timer: float = 0.0
var _turn_cooldown: float = 0.0
var _attack_cooldown_timer: float = 0.0
var _did_attack_hit: bool = false


func _ready() -> void:
	super._ready()
	attack_shape.disabled = true
	attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)


func _setup_animations() -> void:
	sprite.sprite_frames = _build_tiny_rpg_frames(TEX_IDLE, TEX_WALK, TEX_ATTACK, TEX_HURT, TEX_DEATH)


func _apply_facing() -> void:
	super._apply_facing()
	if attack_pivot != null:
		attack_pivot.scale.x = float(facing)


func _on_interrupted_by_hit() -> void:
	_state = State.PATROL
	_state_timer = 0.0
	if attack_shape != null:
		attack_shape.set_deferred(&"disabled", true)


func _tick_ai(delta: float) -> void:
	if _turn_cooldown > 0.0:
		_turn_cooldown -= delta
	if _attack_cooldown_timer > 0.0:
		_attack_cooldown_timer -= delta

	match _state:
		State.PATROL:
			if is_on_floor() and _turn_cooldown <= 0.0:
				if is_on_wall() or not has_floor_ahead():
					set_facing(-facing)
					_turn_cooldown = 0.25

			velocity.x = float(facing) * move_speed

			if _attack_cooldown_timer <= 0.0 and is_on_floor():
				var player := find_player()
				if player != null:
					var dx: float = player.global_position.x - global_position.x
					var dy: float = absf(player.global_position.y - global_position.y)
					if absf(dx) <= lunge_trigger_range and dy <= 34.0:
						set_facing(1 if dx >= 0.0 else -1)
						_state = State.WINDUP
						_state_timer = 0.22
						velocity.x = 0.0
						sprite.play(&"attack")

		State.WINDUP:
			velocity.x = 0.0
			_state_timer -= delta
			if _state_timer <= 0.0:
				_state = State.LUNGE
				_state_timer = 0.28
				_did_attack_hit = false
				attack_shape.disabled = false
				AudioManager.play_sfx(&"enemy_attack")

		State.LUNGE:
			_state_timer -= delta
			if is_on_floor() and not has_floor_ahead():
				velocity.x = 0.0
			else:
				velocity.x = float(facing) * lunge_speed

			if _state_timer <= 0.0:
				attack_shape.disabled = true
				_state = State.PATROL
				_attack_cooldown_timer = lunge_cooldown


func _update_animation() -> void:
	if _state != State.PATROL and _hurt_timer <= 0.0:
		return
	super._update_animation()


func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if _did_attack_hit or _state != State.LUNGE or _is_dying:
		return
	if is_player_stomping(body):
		stomp_kill(body)
		return
	if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
		_did_attack_hit = true
		body.apply_damage(contact_damage, global_position.x)
