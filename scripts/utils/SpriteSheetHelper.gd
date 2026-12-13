class_name SpriteSheetHelper
extends RefCounted
## Utilitário para construir SpriteFrames a partir de spritesheets em grade uniforme.


static func add_strip_animation(
	frames: SpriteFrames,
	anim_name: StringName,
	texture: Texture2D,
	cols: int,
	rows: int = 1,
	total_frames: int = -1,
	fps: float = 10.0,
	loop: bool = true
) -> void:
	## Adiciona uma animação ao SpriteFrames fatiando uma textura em grade (cols x rows).
	if texture == null or cols <= 0 or rows <= 0:
		return

	if not frames.has_animation(anim_name):
		frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)

	var tex_size: Vector2 = texture.get_size()
	var frame_w: float = tex_size.x / float(cols)
	var frame_h: float = tex_size.y / float(rows)
	var max_frames: int = cols * rows if total_frames < 0 else mini(total_frames, cols * rows)

	var added: int = 0
	for row in range(rows):
		for col in range(cols):
			if added >= max_frames:
				return
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
			frames.add_frame(anim_name, atlas)
			added += 1
