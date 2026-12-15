@tool
class_name AltarMapBuilder
extends TileMapLayer
## Constrói a Câmara do Altar (Fase 4 — Duelo Final) com arena simétrica, plataformas táticas e monumentos dos selos.

const TEX_TILESET := preload("res://assets/tilesets/abyss_caves/tileset.png")
const TEX_PROPS := preload("res://assets/tilesets/abyss_caves/props.png")
const TEX_STATUE := preload("res://assets/tilesets/forgotten_ruins/statue.png")

const MAP_WIDTH: int = 48
const MAP_HEIGHT: int = 24

@export var props_container_path: NodePath = ^"../Decorations"


func _ready() -> void:
	build_map()


func build_map() -> void:
	var ts := _create_tileset()
	tile_set = ts
	clear()

	# Chão contínuo da arena (y = 20 -> 320 px).
	for x in range(MAP_WIDTH):
		var col: int = _pick_surface_col(x)
		set_cell(Vector2i(x, 20), 0, Vector2i(col, 23))
		set_cell(Vector2i(x, 21), 0, Vector2i(col, 24))
		for y in range(22, MAP_HEIGHT):
			set_cell(Vector2i(x, y), 0, Vector2i(2 + (x % 2), 2))

	# Paredes fechadas da Câmara do Altar (x = 0..1 e 46..47).
	for y in range(0, 20):
		set_cell(Vector2i(0, y), 0, Vector2i(2, 2))
		set_cell(Vector2i(1, y), 0, Vector2i(3, 2))
		set_cell(Vector2i(46, y), 0, Vector2i(2, 2))
		set_cell(Vector2i(47, y), 0, Vector2i(3, 2))

	# Plataformas elevadas para esquiva tática contra dash e espinhos sombrios.
	_fill_platform(8, 14, 17)
	_fill_platform(33, 39, 17)
	_fill_platform(20, 27, 15)

	_populate_props()


func _pick_surface_col(x: int) -> int:
	match x % 4:
		0:
			return 21
		1:
			return 22
		2:
			return 24
		_:
			return 25


func _fill_platform(x_start: int, x_end: int, y: int) -> void:
	for x in range(x_start, x_end + 1):
		var col: int
		if x == x_start:
			col = 47
		elif x == x_end:
			col = 57
		else:
			col = 48 + ((x - x_start - 1) % 9)
		set_cell(Vector2i(x, y), 0, Vector2i(col, 1))


func _populate_props() -> void:
	var container := get_node_or_null(props_container_path)
	if container == null:
		return

	for child in container.get_children():
		child.queue_free()

	# Monumento central do Altar (estátua da ordem + cristais vermelhos do selo).
	_add_prop(container, TEX_STATUE, Rect2(0, 0, 112, 224), Vector2(384, 320), Vector2(0.55, 0.55), Color(0.85, 0.85, 0.95, 0.9))

	for cx in [280.0, 488.0]:
		_add_prop(container, TEX_TILESET, Rect2(624, 768, 64, 57), Vector2(cx, 320), Vector2(0.75, 0.75), Color(0.98, 0.78, 0.86, 0.95))

	for bx in [112.0, 210.0, 558.0, 656.0]:
		_add_prop(container, TEX_TILESET, Rect2(832, 512, 96, 64), Vector2(bx, 320), Vector2(0.85, 0.85), Color(0.8, 0.8, 0.9, 0.9))

	for sx in [160.0, 608.0]:
		_add_prop(container, TEX_PROPS, Rect2(832, 48, 64, 102), Vector2(sx, 320), Vector2(0.55, 0.55), Color(0.72, 0.76, 0.86, 0.95))


func _add_prop(
	container: Node,
	tex: Texture2D,
	region: Rect2,
	ground_pos: Vector2,
	prop_scale: Vector2 = Vector2.ONE,
	tint: Color = Color.WHITE
) -> void:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.region_enabled = true
	sp.region_rect = region
	sp.centered = false
	sp.scale = prop_scale
	sp.modulate = tint
	sp.position = ground_pos - Vector2(region.size.x * prop_scale.x * 0.5, region.size.y * prop_scale.y)
	container.add_child(sp)


func _create_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var src := TileSetAtlasSource.new()
	src.texture = TEX_TILESET
	src.texture_region_size = Vector2i(16, 16)
	ts.add_source(src, 0)

	var full_poly := PackedVector2Array([
		Vector2(-8, -8),
		Vector2(8, -8),
		Vector2(8, 8),
		Vector2(-8, 8),
	])
	var one_way_poly := PackedVector2Array([
		Vector2(-8, -8),
		Vector2(8, -8),
		Vector2(8, -2),
		Vector2(-8, -2),
	])

	var solid_tiles: Array[Vector2i] = [
		Vector2i(2, 2), Vector2i(3, 2),
		Vector2i(21, 23), Vector2i(22, 23),
		Vector2i(21, 24), Vector2i(22, 24),
		Vector2i(24, 23), Vector2i(25, 23),
		Vector2i(24, 24), Vector2i(25, 24),
	]
	for coords in solid_tiles:
		src.create_tile(coords)
		var data: TileData = src.get_tile_data(coords, 0)
		data.set_collision_polygons_count(0, 1)
		data.set_collision_polygon_points(0, 0, full_poly)

	for col in range(47, 58):
		var coords := Vector2i(col, 1)
		src.create_tile(coords)
		var data: TileData = src.get_tile_data(coords, 0)
		data.set_collision_polygons_count(0, 1)
		data.set_collision_polygon_points(0, 0, one_way_poly)
		data.set_collision_polygon_one_way(0, 0, true)

	return ts
