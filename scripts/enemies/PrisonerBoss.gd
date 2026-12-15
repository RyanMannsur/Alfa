extends EnemyBase
## Boss final: O Prisioneiro (antigo Viajante Encapuzado), com dash sombrio, rajadas arcanas, teleporte e espinhos.

signal boss_health_changed(current: int, max_hp: int)
signal boss_defeated

const TEX_IDLE := preload("res://assets/sprites/boss/malakor_idle.png")
const TEX_WALK := preload("res://assets/sprites/boss/malakor_run.png")
const TEX_ATTACK1 := preload("res://assets/sprites/boss/malakor_attack1.png")
const TEX_ATTACK2 := preload("res://assets/sprites/boss/malakor_attack2.png")
const TEX_HURT := preload("res://assets/sprites/boss/malakor_hurt.png")
const TEX_DEATH := preload("res://assets/sprites/boss/malakor_death.png")
const TEX_TELEPORT := preload("res://assets/vfx/teleport_in.png")
const TEX_BURST := preload("res://assets/vfx/shadow_burst.png")
const SCENE_BOLT := preload("res://scenes/enemies/BossBolt.tscn")
const SCENE_SPIKE := preload("res://scenes/enemies/BossShadowSpike.tscn")

@export var arena_anchors_x: Array[float] = [128.0, 384.0, 640.0]
@export var arena_floor_y: float = 320.0

enum BossState {
	WAIT_INTRO,
	PACE,
	DASH_WINDUP,
	DASH,
	CAST_WINDUP,
	CAST_BOLTS,
	TELEPORT_OUT,
}

const ENRAGED_TINT := Color(1.0, 0.70, 0.88, 1.0)

var _boss_state: BossState = BossState.WAIT_INTRO
var _state_timer: float = 0.0
var _enraged: bool = false
var _pattern_cursor: int = 0
var _shots_left: int = 0
var _shot_interval: float = 0.0
var _teleport_target_x: float = 624.0


func _ready() -> void:
	stomp_vulnerable = false
	add_to_group(&"boss")
	super._ready()
	set_facing(-1)
	health.health_changed.connect(func(c: int, m: int) -> void: boss_health_changed.emit(c, m))


func activate_boss() -> void:
	## Inicia o combate após o diálogo de introdução na Câmara do Altar.
	_boss_state = BossState.PACE
	_state_timer = 0.65


func _setup_animations() -> void:
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"idle", TEX_IDLE, 8, 1, 8, 10.0, true)
	SpriteSheetHelper.add_strip_animation(frames, &"walk", TEX_WALK, 8, 1, 8, 12.0, true)
	SpriteSheetHelper.add_strip_animation(frames, &"attack1", TEX_ATTACK1, 8, 1, 8, 14.0, false)
	SpriteSheetHelper.add_strip_animation(frames, &"attack2", TEX_ATTACK2, 8, 1, 8, 14.0, false)
	SpriteSheetHelper.add_strip_animation(frames, &"hurt", TEX_HURT, 3, 1, 3, 12.0, false)
	SpriteSheetHelper.add_strip_animation(frames, &"death", TEX_DEATH, 7, 1, 7, 10.0, false)
	sprite.sprite_frames = frames


func take_hit(damage: int, attacker_x: float) -> bool:
	## Sobrescreve recuo padrão para evitar stun-lock do Boss durante ataques.
	if _is_dying or _boss_state == BossState.WAIT_INTRO or _boss_state == BossState.TELEPORT_OUT:
		return false
	if health.take_damage(damage, false):
		var push_dir: float = signf(global_position.x - attacker_x)
		if push_dir == 0.0:
			push_dir = float(-facing)
		if _boss_state == BossState.PACE:
			velocity.x = push_dir * 65.0
		AudioManager.play_sfx(&"enemy_hit")
		OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -24), TEX_HIT_SPARK, 8, 1, 8, 22.0, push_dir < 0.0, Vector2(0.85, 0.85))
		if not _enraged and health.current_health > 0 and health.current_health <= int(health.max_health / 2):
			_enter_enraged_phase()
		grant_life_on_hit()
		return true
	return false


func _enter_enraged_phase() -> void:
	_enraged = true
	OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -28), TEX_BURST, 8, 2, 14, 20.0, false, Vector2(0.95, 0.95))
	AudioManager.play_sfx(&"enemy_attack", false)


func _tick_ai(delta: float) -> void:
	var player := find_player()

	match _boss_state:
		BossState.WAIT_INTRO:
			velocity.x = 0.0
			if player != null:
				set_facing(1 if player.global_position.x >= global_position.x else -1)

		BossState.PACE:
			_state_timer -= delta
			if player != null:
				var dx: float = player.global_position.x - global_position.x
				if absf(dx) > 12.0:
					set_facing(1 if dx >= 0.0 else -1)
				var desired_speed: float = 78.0 if _enraged else 56.0
				velocity.x = float(facing) * desired_speed if absf(dx) > 64.0 else 0.0
			else:
				velocity.x = 0.0

			if _state_timer <= 0.0:
				_start_next_attack(player)

		BossState.DASH_WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_boss_state = BossState.DASH
				_state_timer = 0.48 if _enraged else 0.54
				AudioManager.play_sfx(&"enemy_attack")
				OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -24), TEX_DEATH_POOF, 8, 2, 13, 24.0, facing < 0, Vector2(0.75, 0.75))

		BossState.DASH:
			_state_timer -= delta
			var dash_speed: float = 355.0 if _enraged else 295.0
			velocity.x = float(facing) * dash_speed
			if is_on_wall() or _state_timer <= 0.0:
				velocity.x = 0.0
				_boss_state = BossState.PACE
				_state_timer = 0.46 if _enraged else 0.72

		BossState.CAST_WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if player != null:
				set_facing(1 if player.global_position.x >= global_position.x else -1)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_boss_state = BossState.CAST_BOLTS
				_shots_left = 2
				_shot_interval = 0.0

		BossState.CAST_BOLTS:
			velocity.x = 0.0
			_shot_interval -= delta
			if _shot_interval <= 0.0 and _shots_left > 0:
				_fire_boss_bolts(player)
				_shots_left -= 1
				_shot_interval = 0.28 if _enraged else 0.36
			elif _shots_left <= 0 and _shot_interval <= -0.15:
				_boss_state = BossState.PACE
				_state_timer = 0.50 if _enraged else 0.78

		BossState.TELEPORT_OUT:
			velocity.x = 0.0
			_state_timer -= delta
			if _state_timer <= 0.0:
				_complete_teleport_and_summon_spikes(player)


func _start_next_attack(player: Node2D) -> void:
	if player != null:
		set_facing(1 if player.global_position.x >= global_position.x else -1)

	var choice: int = _pattern_cursor % 3
	_pattern_cursor += 1

	match choice:
		0:
			_boss_state = BossState.CAST_WINDUP
			_state_timer = 0.28 if _enraged else 0.38
		1:
			_boss_state = BossState.DASH_WINDUP
			_state_timer = 0.30 if _enraged else 0.40
		_:
			_begin_teleport(player)


func _fire_boss_bolts(player: Node2D) -> void:
	if get_parent() == null:
		return
	var spawn_pos: Vector2 = global_position + Vector2(float(facing) * 20.0, -24.0)
	var base_dir := Vector2(float(facing), 0.0)
	if player != null and is_instance_valid(player):
		base_dir = ((player.global_position + Vector2(0.0, -16.0)) - spawn_pos).normalized()

	var angles: Array[float] = [0.0]
	if _enraged:
		angles = [-0.22, 0.0, 0.22]
	for ang in angles:
		var bolt: Area2D = SCENE_BOLT.instantiate()
		bolt.global_position = spawn_pos
		bolt.direction = base_dir.rotated(ang)
		bolt.speed = 215.0 if _enraged else 185.0
		get_parent().add_child(bolt)
	AudioManager.play_sfx(&"enemy_attack")


func _begin_teleport(player: Node2D) -> void:
	_boss_state = BossState.TELEPORT_OUT
	_state_timer = 0.30 if _enraged else 0.36
	damage_area.set_deferred(&"monitoring", false)
	sprite.visible = false
	OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -24), TEX_TELEPORT, 8, 3, 19, 28.0, false, Vector2(1.1, 1.1))

	var best_x: float = arena_anchors_x[0]
	var best_dist: float = -1.0
	var player_x: float = player.global_position.x if player != null else 384.0
	for anchor_x in arena_anchors_x:
		var d: float = absf(anchor_x - player_x)
		if d > best_dist:
			best_dist = d
			best_x = anchor_x
	_teleport_target_x = best_x


func _complete_teleport_and_summon_spikes(player: Node2D) -> void:
	global_position = Vector2(_teleport_target_x, arena_floor_y)
	sprite.visible = true
	damage_area.set_deferred(&"monitoring", true)
	OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -24), TEX_TELEPORT, 8, 3, 19, 28.0, false, Vector2(1.1, 1.1))
	if player != null:
		set_facing(1 if player.global_position.x >= global_position.x else -1)
	_summon_shadow_spikes(player)
	_boss_state = BossState.PACE
	_state_timer = 0.55 if _enraged else 0.82


func _summon_shadow_spikes(player: Node2D) -> void:
	if get_parent() == null:
		return
	var center_x: float = player.global_position.x if player != null else 384.0
	var offsets: Array[float] = [-54.0, 54.0]
	if _enraged:
		offsets = [-96.0, 0.0, 96.0]
	for off in offsets:
		var spike: Node2D = SCENE_SPIKE.instantiate()
		spike.global_position = Vector2(clampf(center_x + off, 72.0, 696.0), arena_floor_y)
		get_parent().add_child(spike)


func _update_animation() -> void:
	if not sprite.visible:
		return

	var base_mod: Color = ENRAGED_TINT if _enraged else Color.WHITE
	if _boss_state == BossState.DASH_WINDUP or _boss_state == BossState.CAST_WINDUP:
		sprite.modulate = Color(1.0, 0.48, 0.62, 1.0)
	elif sprite.modulate == Color.WHITE or sprite.modulate == ENRAGED_TINT or sprite.modulate.g < 0.55:
		sprite.modulate = base_mod

	if _boss_state == BossState.DASH or _boss_state == BossState.DASH_WINDUP:
		if sprite.animation != &"attack2":
			sprite.play(&"attack2")
		return

	if _boss_state == BossState.CAST_WINDUP or _boss_state == BossState.CAST_BOLTS:
		if sprite.animation != &"attack1":
			sprite.play(&"attack1")
		return

	if absf(velocity.x) > 8.0:
		if sprite.animation != &"walk":
			sprite.play(&"walk")
	else:
		if sprite.animation != &"idle":
			sprite.play(&"idle")


func _on_damaged(_amount: int) -> void:
	sprite.modulate = Color(1.0, 0.35, 0.35, 1.0)
	var target_col: Color = ENRAGED_TINT if _enraged else Color.WHITE
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", target_col, 0.16)


func _on_died() -> void:
	_is_dying = true
	velocity = Vector2.ZERO
	sprite.visible = true
	sprite.modulate = Color.WHITE
	body_shape.set_deferred(&"disabled", true)
	damage_area.set_deferred(&"monitoring", false)
	OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -28), TEX_BURST, 8, 2, 14, 18.0, false, Vector2(1.25, 1.25))
	sprite.play(&"death")
	boss_defeated.emit()

	var tween := create_tween()
	tween.tween_interval(0.70)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.35)
	tween.finished.connect(queue_free)
