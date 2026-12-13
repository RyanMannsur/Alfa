class_name OneShotVfx
extends AnimatedSprite2D
## Efeito visual temporário que reproduz uma animação uma única vez e se remove da cena.


static func spawn(
	parent: Node,
	world_pos: Vector2,
	texture: Texture2D,
	cols: int,
	rows: int,
	total_frames: int,
	fps: float = 16.0,
	flip_horizontal: bool = false,
	vfx_scale: Vector2 = Vector2.ONE
) -> void:
	if parent == null or texture == null:
		return

	var vfx := OneShotVfx.new()
	var frames := SpriteFrames.new()
	SpriteSheetHelper.add_strip_animation(frames, &"play", texture, cols, rows, total_frames, fps, false)
	vfx.sprite_frames = frames
	vfx.global_position = world_pos
	vfx.flip_h = flip_horizontal
	vfx.scale = vfx_scale
	vfx.z_index = 15
	parent.add_child(vfx)
	vfx.animation_finished.connect(vfx.queue_free)
	vfx.play(&"play")
