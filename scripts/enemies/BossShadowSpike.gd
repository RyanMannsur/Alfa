extends Node2D
## Erupção de espinhos sombrios no chão com telegrafo visual antes do dano ativo.

const TEX_SPIKES := preload("res://assets/vfx/shadow_spikes.png")

@export var damage: int = 1
@export var telegraph_time: float = 0.52
@export var active_time: float = 0.42

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_area: Area2D = $DamageArea

var _timer: float = 0.0
var _phase: int = 0  # 0 = telegraph, 1 = active, 2 = fading


func _ready() -> void:
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"erupt", TEX_SPIKES, 8, 3, 22, 18.0, false)
	sprite.sprite_frames = frames
	sprite.play(&"erupt")
	sprite.modulate = Color(1.0, 0.72, 0.82, 0.85)
	damage_area.monitoring = false
	_timer = telegraph_time


func _physics_process(delta: float) -> void:
	_timer -= delta
	if _phase == 0 and _timer <= 0.0:
		_phase = 1
		_timer = active_time
		sprite.modulate = Color.WHITE
		damage_area.monitoring = true
		AudioManager.play_sfx(&"enemy_attack")
	elif _phase == 1:
		for body in damage_area.get_overlapping_bodies():
			if body.is_in_group(&"player") and body.has_method(&"apply_damage"):
				body.apply_damage(damage, global_position.x)
		if _timer <= 0.0:
			_phase = 2
			damage_area.monitoring = false
			var tween := create_tween()
			tween.tween_property(self, "modulate:a", 0.0, 0.25)
			tween.finished.connect(queue_free)
