class_name EnemyBase
extends CharacterBody2D
## Classe base modular para inimigos 2D com vida, gravidade, dano ao jogador, stomp e VFX.

const TEX_HIT_SPARK := preload("res://assets/vfx/hit_spark.png")
const TEX_DEATH_POOF := preload("res://assets/vfx/death_poof.png")

@export var move_speed: float = 52.0
@export var contact_damage: int = 1
@export var gravity: float = 920.0
@export var hurt_stun_time: float = 0.22
@export var stomp_vulnerable: bool = true
@export var stomp_height_threshold: float = 13.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var health: HealthComponent = $HealthComponent
@onready var damage_area: Area2D = $DamageArea
@onready var ledge_ray: RayCast2D = $LedgeRay

var stomp_area: Area2D = null
var facing: int = -1
var _hurt_timer: float = 0.0
var _is_dying: bool = false


func _ready() -> void:
	add_to_group(&"enemies")
	_setup_animations()
	_apply_facing()

	stomp_area = get_node_or_null("StompArea") as Area2D
	if stomp_area != null:
		stomp_area.body_entered.connect(_on_stomp_area_body_entered)

	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	sprite.play(&"idle")


func _physics_process(delta: float) -> void:
	if _is_dying:
		return

	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 520.0)

	if _hurt_timer > 0.0:
		_hurt_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
	else:
		_tick_ai(delta)

	move_and_slide()
	if not _check_stomp_overlap():
		_check_contact_damage()
	_update_animation()


func take_hit(damage: int, attacker_x: float) -> bool:
	## Recebe ataque da protagonista com recuo e efeito de impacto. Retorna true se o dano entrou.
	if _is_dying:
		return false
	if health.take_damage(damage, true):
		var push_dir: float = signf(global_position.x - attacker_x)
		if push_dir == 0.0:
			push_dir = float(-facing)
		velocity = Vector2(push_dir * 120.0, -90.0)
		_hurt_timer = hurt_stun_time
		_on_interrupted_by_hit()
		AudioManager.play_sfx(&"enemy_hit")
		OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -14), TEX_HIT_SPARK, 8, 1, 8, 22.0, push_dir < 0.0, Vector2(0.7, 0.7))
		grant_life_on_hit()
		return true
	return false


func grant_life_on_hit() -> void:
	## Qualquer dano que entra num boss devolve 1 de vida à protagonista.
	if not is_in_group(&"boss"):
		return
	var player := find_player()
	if player == null:
		return
	var life := player.get_node_or_null("HealthComponent") as HealthComponent
	if life != null:
		life.heal(1)


func stomp_kill(player: Node2D) -> void:
	## Mata o inimigo imediatamente quando a protagonista pisa em sua cabeça.
	if _is_dying or not stomp_vulnerable:
		return
	_on_interrupted_by_hit()
	if player.has_method(&"bounce_from_stomp"):
		player.bounce_from_stomp()
	OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -18), TEX_HIT_SPARK, 8, 1, 8, 24.0, false, Vector2(0.75, 0.75))
	health.kill()


func is_player_stomping(body: Node2D) -> bool:
	if not stomp_vulnerable or body == null or not body.is_in_group(&"player"):
		return false
	if not (body is CharacterBody2D):
		return false
	if body.has_method(&"can_stomp_enemy") and not body.can_stomp_enemy():
		return false
	var player_body := body as CharacterBody2D
	return player_body.velocity.y > 40.0 and player_body.global_position.y <= global_position.y - stomp_height_threshold


func set_facing(dir: int) -> void:
	var normalized: int = 1 if dir >= 0 else -1
	if facing == normalized:
		return
	facing = normalized
	_apply_facing()


func has_floor_ahead() -> bool:
	ledge_ray.force_raycast_update()
	return ledge_ray.is_colliding()


func find_player() -> Node2D:
	return get_tree().get_first_node_in_group(&"player") as Node2D


func _apply_facing() -> void:
	if sprite != null:
		sprite.flip_h = (facing < 0)
	if ledge_ray != null:
		ledge_ray.position.x = absf(ledge_ray.position.x) * float(facing)


func _tick_ai(_delta: float) -> void:
	pass


func _on_interrupted_by_hit() -> void:
	pass


func _setup_animations() -> void:
	pass


func _build_tiny_rpg_frames(
	tex_idle: Texture2D,
	tex_walk: Texture2D,
	tex_attack: Texture2D,
	tex_hurt: Texture2D,
	tex_death: Texture2D,
	tex_attack_02: Texture2D = null
) -> SpriteFrames:
	## Helper compartilhado para inimigos 100x100 do pacote Tiny RPG.
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"idle", tex_idle, int(tex_idle.get_width() / 100), 1, -1, 8.0, true)
	SpriteSheetHelper.add_strip_animation(frames, &"walk", tex_walk, int(tex_walk.get_width() / 100), 1, -1, 10.0, true)
	SpriteSheetHelper.add_strip_animation(frames, &"attack", tex_attack, int(tex_attack.get_width() / 100), 1, -1, 16.0, false)
	if tex_attack_02 != null:
		SpriteSheetHelper.add_strip_animation(frames, &"attack_02", tex_attack_02, int(tex_attack_02.get_width() / 100), 1, -1, 15.0, false)
	SpriteSheetHelper.add_strip_animation(frames, &"hurt", tex_hurt, int(tex_hurt.get_width() / 100), 1, -1, 12.0, false)
	SpriteSheetHelper.add_strip_animation(frames, &"death", tex_death, int(tex_death.get_width() / 100), 1, -1, 10.0, false)
	return frames


func _check_stomp_overlap() -> bool:
	if stomp_area == null or not stomp_vulnerable:
		return false
	for body in stomp_area.get_overlapping_bodies():
		if is_player_stomping(body):
			stomp_kill(body)
			return true
	return false


func _on_stomp_area_body_entered(body: Node2D) -> void:
	if _is_dying:
		return
	if is_player_stomping(body):
		stomp_kill(body)


func _check_contact_damage() -> void:
	for body in damage_area.get_overlapping_bodies():
		if is_player_stomping(body):
			stomp_kill(body)
			return
		if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
			body.apply_damage(contact_damage, global_position.x)


func _update_animation() -> void:
	if _hurt_timer > 0.0:
		if sprite.animation != &"hurt":
			sprite.play(&"hurt")
		return

	if absf(velocity.x) > 8.0:
		if sprite.animation != &"walk":
			sprite.play(&"walk")
	else:
		if sprite.animation != &"idle":
			sprite.play(&"idle")


func _on_damaged(_amount: int) -> void:
	sprite.modulate = Color(1.0, 0.4, 0.4, 1.0)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.16)


func _on_died() -> void:
	_is_dying = true
	velocity = Vector2.ZERO
	body_shape.set_deferred(&"disabled", true)
	damage_area.set_deferred(&"monitoring", false)
	if stomp_area != null:
		stomp_area.set_deferred(&"monitoring", false)
	OneShotVfx.spawn(get_parent(), global_position + Vector2(0, -14), TEX_DEATH_POOF, 8, 2, 13, 20.0, false, Vector2(0.85, 0.85))
	sprite.play(&"death")
	sprite.animation_finished.connect(queue_free, CONNECT_ONE_SHOT)
