extends CharacterBody2D
## Protagonista feminina com movimentação de plataforma de precisão e ataque corpo a corpo.

signal health_changed(current: int, max_health: int)
signal died
signal stood_up
signal power_cooldown_updated(shield_ready: bool, ranged_ready: bool)

const TEX_IDLE := preload("res://assets/sprites/player/idle.png")
const TEX_WALK := preload("res://assets/sprites/player/walk.png")
const TEX_FROM_IDLE := preload("res://assets/sprites/player/from_idle.png")
const TEX_SLASH := preload("res://assets/vfx/dagger_slash.png")
const TEX_JUMP_RING := preload("res://assets/vfx/double_jump_ring.png")
const TEX_STEP_PUFF := preload("res://assets/vfx/footstep_puff.png")
const TEX_SHIELD := preload("res://assets/vfx/shield_bubble.png")
const SCENE_OLYRA_BOLT := preload("res://scenes/player/OlyraBolt.tscn")

@export_group("Movimento")
@export var move_speed: float = 155.0
@export var acceleration: float = 1400.0
@export var friction: float = 1600.0

@export_group("Pulo e Gravidade")
@export var jump_velocity: float = -315.0
@export var gravity: float = 920.0
@export var fall_gravity_multiplier: float = 1.45
@export var jump_cut_multiplier: float = 0.5
@export var coyote_time: float = 0.11
@export var jump_buffer_time: float = 0.11

@export_group("Combate")
@export var attack_damage: int = 1
@export var attack_duration: float = 0.22
@export var attack_cooldown: float = 0.30

@export_group("Poderes do Selo")
@export var shield_unlocked: bool = false
@export var ranged_unlocked: bool = false
@export var shield_duration: float = 1.6
@export var shield_cooldown: float = 3.2
@export var ranged_damage: int = 1
@export var ranged_cooldown: float = 0.80

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: HealthComponent = $HealthComponent
@onready var attack_pivot: Node2D = $AttackPivot
@onready var attack_hitbox: Area2D = $AttackPivot/AttackHitbox
@onready var attack_shape: CollisionShape2D = $AttackPivot/AttackHitbox/CollisionShape2D
@onready var slash_vfx: AnimatedSprite2D = $AttackPivot/SlashVfx
@onready var shield_vfx: AnimatedSprite2D = $ShieldBubble
@onready var shield_area: Area2D = $ShieldBlockArea

var _facing: int = 1
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_cooldown_timer: float = 0.0
var _shield_timer: float = 0.0
var _shield_cooldown_timer: float = 0.0
var _shield_block_sfx_timer: float = 0.0
var _ranged_cooldown_timer: float = 0.0
var _was_shield_ready: bool = true
var _was_ranged_ready: bool = true
var _is_attacking: bool = false
var _controls_locked: bool = false
var _is_lying_down: bool = false
var _was_on_floor: bool = false
var _stomp_blocked_until_land: bool = false
var _last_safe_position: Vector2 = Vector2.ZERO
var _hit_targets: Array[Node] = []


func _ready() -> void:
	add_to_group(&"player")
	_last_safe_position = global_position
	_setup_animations()
	sprite.flip_h = (_facing > 0)
	attack_pivot.scale.x = float(_facing)

	attack_shape.disabled = true
	slash_vfx.visible = false
	slash_vfx.animation_finished.connect(_on_slash_finished)
	attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)
	shield_vfx.visible = false
	shield_area.monitoring = false
	shield_area.area_entered.connect(_on_shield_area_entered)

	health.health_changed.connect(func(c: int, m: int) -> void: health_changed.emit(c, m))
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	health_changed.emit(health.current_health, health.max_health)


func _physics_process(delta: float) -> void:
	if health.is_dead():
		return

	_update_timers(delta)
	_apply_gravity(delta)

	if not _controls_locked:
		_handle_movement(delta)
		_handle_jump()
		_handle_attack()
		_handle_ranged_attack()
		_handle_shield()
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	move_and_slide()
	_handle_landing_fx()
	_update_visuals()


func apply_damage(amount: int, knockback_from_x: float) -> void:
	## Chamado por inimigos ou perigos quando atingem a protagonista.
	if _controls_locked or health.is_dead():
		return
	if _shield_timer > 0.0:
		if _shield_block_sfx_timer <= 0.0:
			AudioManager.play_sfx(&"shield", true)
			_shield_block_sfx_timer = 0.35
		return
	if health.take_damage(amount):
		_stomp_blocked_until_land = true
		var push_dir: float = signf(global_position.x - knockback_from_x)
		if push_dir == 0.0:
			push_dir = -float(_facing)
		velocity = Vector2(push_dir * 185.0, -135.0)


func can_stomp_enemy() -> bool:
	## Impede que o recuo ao bater de frente no inimigo vire um pisão acidental no ar.
	return not health.is_dead() and not _stomp_blocked_until_land and not is_on_floor() and velocity.y > 40.0


func fall_into_pit() -> void:
	## Chamado pela KillZone ao cair em um buraco.
	if health.infinite_health:
		velocity = Vector2.ZERO
		global_position = _last_safe_position + Vector2(0, -4)
		return
	health.kill()


func bounce_from_stomp() -> void:
	## Impulso vertical ao pisar na cabeça de um inimigo (estilo Mario).
	var holding_jump: bool = Input.is_action_pressed(&"jump")
	velocity.y = -320.0 if holding_jump else -250.0
	_coyote_timer = 0.0
	AudioManager.play_sfx(&"stomp")
	OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -2), TEX_JUMP_RING, 8, 2, 9, 22.0, false, Vector2(0.7, 0.7))


func set_controls_locked(locked: bool) -> void:
	_controls_locked = locked
	if locked:
		velocity = Vector2.ZERO
		_end_attack()
		if not _is_lying_down:
			sprite.play(&"idle")


func set_lying_down(lying: bool) -> void:
	## Coloca a protagonista deitada no chão para cenas de despertar.
	_is_lying_down = lying
	if lying:
		set_controls_locked(true)
		sprite.play(&"jump")
		sprite.pause()
		sprite.frame = 0
		sprite.rotation_degrees = -90.0
		sprite.position = Vector2(-6.0, -11.0)
	else:
		sprite.rotation_degrees = 0.0
		sprite.position = Vector2(0.0, -24.0)
		sprite.play(&"idle")


func stand_up() -> void:
	## Anima a protagonista se levantando do chão e emite stood_up ao concluir.
	if not _is_lying_down:
		stood_up.emit()
		return

	var tween := create_tween()
	tween.tween_interval(0.12)
	tween.set_parallel(true)
	tween.tween_property(sprite, "rotation_degrees", 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "position", Vector2(0.0, -24.0), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.set_parallel(false)
	tween.finished.connect(func() -> void:
		_is_lying_down = false
		sprite.play(&"idle")
		OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -2), TEX_STEP_PUFF, 8, 2, 9, 18.0, false, Vector2(0.75, 0.75))
		stood_up.emit()
	)


func _setup_animations() -> void:
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"idle", TEX_IDLE, 10, 1, 10, 10.0, true)
	SpriteSheetHelper.add_strip_animation(frames, &"walk", TEX_WALK, 4, 6, 24, 24.0, true)
	SpriteSheetHelper.add_strip_animation(frames, &"jump", TEX_FROM_IDLE, 2, 1, 2, 8.0, false)
	sprite.sprite_frames = frames
	sprite.play(&"idle")

	var slash_frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(slash_frames, &"slash", TEX_SLASH, 7, 1, 7, 28.0, false)
	slash_vfx.sprite_frames = slash_frames

	var shield_frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(shield_frames, &"active", TEX_SHIELD, 8, 2, 16, 20.0, true)
	shield_vfx.sprite_frames = shield_frames


func _update_timers(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if Input.is_action_just_pressed(&"jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	if _attack_cooldown_timer > 0.0:
		_attack_cooldown_timer -= delta

	if _is_attacking:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			_end_attack()

	if _shield_block_sfx_timer > 0.0:
		_shield_block_sfx_timer = maxf(0.0, _shield_block_sfx_timer - delta)

	if _shield_timer > 0.0:
		_shield_timer -= delta
		for area in shield_area.get_overlapping_areas():
			_intercept_projectile(area)
		if _shield_timer <= 0.0:
			_end_shield()

	if _shield_cooldown_timer > 0.0:
		_shield_cooldown_timer = maxf(0.0, _shield_cooldown_timer - delta)
	if _ranged_cooldown_timer > 0.0:
		_ranged_cooldown_timer = maxf(0.0, _ranged_cooldown_timer - delta)

	var shield_ready_now: bool = (_shield_cooldown_timer <= 0.0 and _shield_timer <= 0.0)
	var ranged_ready_now: bool = (_ranged_cooldown_timer <= 0.0)
	if shield_ready_now != _was_shield_ready or ranged_ready_now != _was_ranged_ready:
		_was_shield_ready = shield_ready_now
		_was_ranged_ready = ranged_ready_now
		power_cooldown_updated.emit(shield_ready_now, ranged_ready_now)


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		return
	var mult: float = fall_gravity_multiplier if velocity.y > 0.0 else 1.0
	velocity.y = minf(velocity.y + gravity * mult * delta, 520.0)


func _handle_movement(delta: float) -> void:
	var dir: float = Input.get_axis(&"move_left", &"move_right")
	if absf(dir) > 0.05:
		velocity.x = move_toward(velocity.x, dir * move_speed, acceleration * delta)
		if not _is_attacking:
			_set_facing(1 if dir > 0.0 else -1)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)


func _handle_jump() -> void:
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_stomp_blocked_until_land = false
		AudioManager.play_sfx(&"jump")
		OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -2), TEX_JUMP_RING, 8, 2, 9, 20.0, false, Vector2(0.75, 0.75))

	if Input.is_action_just_released(&"jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier


func _handle_attack() -> void:
	if not Input.is_action_just_pressed(&"attack"):
		return
	if _is_attacking or _attack_cooldown_timer > 0.0:
		return

	_is_attacking = true
	_attack_timer = attack_duration
	_attack_cooldown_timer = attack_cooldown
	_hit_targets.clear()
	attack_shape.disabled = false
	slash_vfx.visible = true
	slash_vfx.play(&"slash")
	AudioManager.play_sfx(&"attack")


func _end_attack() -> void:
	_is_attacking = false
	attack_shape.disabled = true


func unlock_seal_powers() -> void:
	## Desbloqueia o escudo e a lança de luz de Olyra (usados no Duelo Final).
	shield_unlocked = true
	ranged_unlocked = true
	power_cooldown_updated.emit(true, true)


func _handle_ranged_attack() -> void:
	if not ranged_unlocked or not Input.is_action_just_pressed(&"ranged_attack"):
		return
	if _ranged_cooldown_timer > 0.0 or get_parent() == null:
		return

	_ranged_cooldown_timer = ranged_cooldown
	var bolt: Area2D = SCENE_OLYRA_BOLT.instantiate()
	bolt.global_position = global_position + Vector2(float(_facing) * 18.0, -20.0)
	bolt.direction = Vector2(float(_facing), 0.0)
	bolt.damage = ranged_damage
	get_parent().add_child(bolt)
	AudioManager.play_sfx(&"holy_bolt")


func _handle_shield() -> void:
	if not shield_unlocked or not Input.is_action_just_pressed(&"shield"):
		return
	if _shield_timer > 0.0 or _shield_cooldown_timer > 0.0:
		return

	_shield_timer = shield_duration
	_shield_cooldown_timer = shield_duration + shield_cooldown
	shield_vfx.visible = true
	shield_vfx.play(&"active")
	shield_area.monitoring = true
	AudioManager.play_sfx(&"shield", false)


func _end_shield() -> void:
	_shield_timer = 0.0
	shield_vfx.visible = false
	shield_vfx.stop()
	shield_area.set_deferred(&"monitoring", false)


func _on_shield_area_entered(area: Area2D) -> void:
	if _shield_timer > 0.0:
		_intercept_projectile(area)


func _intercept_projectile(area: Area2D) -> void:
	if area == null or not is_instance_valid(area):
		return
	if area.is_in_group(&"enemy_projectiles"):
		if area.has_method(&"block_by_shield"):
			area.block_by_shield()
		else:
			area.queue_free()
		AudioManager.play_sfx(&"shield", true)


func _on_slash_finished() -> void:
	slash_vfx.visible = false


func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if not _is_attacking or body in _hit_targets:
		return
	if body.has_method(&"take_hit"):
		_hit_targets.append(body)
		body.take_hit(attack_damage, global_position.x)


func _set_facing(dir: int) -> void:
	if _facing == dir:
		return
	_facing = dir
	# O spritesheet original da protagonista olha para a esquerda; flip_h=true aponta para a direita.
	sprite.flip_h = (_facing > 0)
	attack_pivot.scale.x = float(_facing)


func _handle_landing_fx() -> void:
	var on_floor_now: bool = is_on_floor()
	if on_floor_now:
		_stomp_blocked_until_land = false
		_last_safe_position = global_position
	if on_floor_now and not _was_on_floor and velocity.y >= 0.0:
		OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -2), TEX_STEP_PUFF, 8, 2, 9, 20.0, _facing < 0, Vector2(0.8, 0.8))
	_was_on_floor = on_floor_now


func _update_visuals() -> void:
	if _is_lying_down:
		return
	if health.is_invulnerable():
		sprite.modulate.a = 0.45 if int(Time.get_ticks_msec() / 70) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0

	if not is_on_floor():
		if sprite.animation != &"jump":
			sprite.play(&"jump")
		return

	if absf(velocity.x) > 15.0:
		if sprite.animation != &"walk":
			sprite.play(&"walk")
	else:
		if sprite.animation != &"idle":
			sprite.play(&"idle")


func _on_damaged(_amount: int) -> void:
	AudioManager.play_sfx(&"player_hurt")
	sprite.modulate = Color(1.0, 0.45, 0.45, 1.0)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.18)


func _on_died() -> void:
	set_controls_locked(true)
	died.emit()
