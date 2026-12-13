extends EnemyBase
## Inimigo perseguidor (Demon) com golpe corpo a corpo e disparo de projétil à distância.

const TEX_IDLE := preload("res://assets/sprites/enemies/demon/idle.png")
const TEX_WALK := preload("res://assets/sprites/enemies/demon/walk.png")
const TEX_ATTACK := preload("res://assets/sprites/enemies/demon/attack_01.png")
const TEX_ATTACK_02 := preload("res://assets/sprites/enemies/demon/attack_02.png")
const TEX_HURT := preload("res://assets/sprites/enemies/demon/hurt.png")
const TEX_DEATH := preload("res://assets/sprites/enemies/demon/death.png")
const SCENE_PROJECTILE := preload("res://scenes/enemies/EnemyProjectile.tscn")

@export var chase_speed: float = 92.0
@export var melee_range: float = 34.0
@export var ranged_min_range: float = 56.0
@export var ranged_max_range: float = 165.0
@export var ranged_cooldown: float = 2.0

@onready var detection_area: Area2D = $DetectionArea
@onready var attack_pivot: Node2D = $AttackPivot
@onready var attack_hitbox: Area2D = $AttackPivot/AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackPivot/AttackHitbox/CollisionShape2D

enum ActionState { MOVE, MELEE, RANGED_CAST }

var _target: Node2D = null
var _action: ActionState = ActionState.MOVE
var _action_timer: float = 0.0
var _ranged_timer: float = 0.7
var _shot_fired: bool = false
var _melee_hit: bool = false


func _ready() -> void:
	super._ready()
	attack_shape.disabled = true
	detection_area.body_entered.connect(_on_detection_entered)
	detection_area.body_exited.connect(_on_detection_exited)
	attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)


func _setup_animations() -> void:
	sprite.sprite_frames = _build_tiny_rpg_frames(TEX_IDLE, TEX_WALK, TEX_ATTACK, TEX_HURT, TEX_DEATH, TEX_ATTACK_02)


func _apply_facing() -> void:
	super._apply_facing()
	if attack_pivot != null:
		attack_pivot.scale.x = float(facing)


func _on_interrupted_by_hit() -> void:
	_action = ActionState.MOVE
	_action_timer = 0.0
	if attack_shape != null:
		attack_shape.set_deferred(&"disabled", true)


func _tick_ai(delta: float) -> void:
	if _ranged_timer > 0.0:
		_ranged_timer -= delta

	match _action:
		ActionState.MELEE:
			velocity.x = move_toward(velocity.x, 0.0, 350.0 * delta)
			_action_timer -= delta
			if _action_timer <= 0.25 and _action_timer > 0.05:
				attack_shape.disabled = false
			else:
				attack_shape.disabled = true

			if _action_timer <= 0.0:
				attack_shape.disabled = true
				_action = ActionState.MOVE
			return

		ActionState.RANGED_CAST:
			velocity.x = move_toward(velocity.x, 0.0, 350.0 * delta)
			_action_timer -= delta
			if not _shot_fired and _action_timer <= 0.22:
				_shot_fired = true
				_fire_projectile()
			if _action_timer <= 0.0:
				_action = ActionState.MOVE
			return

		ActionState.MOVE:
			pass

	if _target != null and is_instance_valid(_target):
		var dx: float = _target.global_position.x - global_position.x
		var dy: float = absf(_target.global_position.y - global_position.y)
		var dist_x: float = absf(dx)
		if dist_x > 4.0:
			set_facing(1 if dx > 0.0 else -1)

		if dist_x <= melee_range and dy <= 30.0:
			_action = ActionState.MELEE
			_action_timer = 0.42
			_melee_hit = false
			velocity.x = float(facing) * 40.0
			sprite.play(&"attack")
			AudioManager.play_sfx(&"enemy_attack")
			return

		if _ranged_timer <= 0.0 and dist_x >= ranged_min_range and dist_x <= ranged_max_range and dy <= 64.0:
			_action = ActionState.RANGED_CAST
			_action_timer = 0.45
			_ranged_timer = ranged_cooldown
			_shot_fired = false
			velocity.x = 0.0
			sprite.play(&"attack_02")
			return

		if is_on_floor() and not has_floor_ahead():
			velocity.x = 0.0
		else:
			velocity.x = float(facing) * chase_speed
	else:
		if is_on_floor() and (is_on_wall() or not has_floor_ahead()):
			set_facing(-facing)
		velocity.x = float(facing) * (move_speed * 0.75)


func _fire_projectile() -> void:
	if get_parent() == null:
		return
	var proj: Area2D = SCENE_PROJECTILE.instantiate()
	var spawn_pos: Vector2 = global_position + Vector2(float(facing) * 16.0, -16.0)
	proj.global_position = spawn_pos

	var dir := Vector2(float(facing), 0.0)
	if _target != null and is_instance_valid(_target):
		var aim_pos: Vector2 = _target.global_position + Vector2(0.0, -16.0)
		dir = (aim_pos - spawn_pos).normalized()
	proj.direction = dir
	get_parent().add_child(proj)
	AudioManager.play_sfx(&"enemy_attack")


func _update_animation() -> void:
	if _action != ActionState.MOVE and _hurt_timer <= 0.0:
		return
	super._update_animation()


func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if _melee_hit or _action != ActionState.MELEE or _is_dying:
		return
	if is_player_stomping(body):
		stomp_kill(body)
		return
	if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
		_melee_hit = true
		body.apply_damage(contact_damage, global_position.x)


func _on_detection_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		_target = body


func _on_detection_exited(body: Node2D) -> void:
	if body == _target:
		_target = null
