@tool
class_name CaveMapBuilder
extends TileMapLayer
## Constrói o TileSet 16x16 e o terreno das Cavernas do Abismo (Fase 3) com pontes de madeira e tetos de pedra.

const TEX_TILESET := preload("res://assets/tilesets/abyss_caves/tileset.png")
const TEX_PROPS := preload("res://assets/tilesets/abyss_caves/props.png")

const MAP_WIDTH: int = 416
const MAP_HEIGHT: int = 24

@export var decor_layer_path: NodePath = ^"../DecorMap"
@export var props_container_path: NodePath = ^"../Decorations"


func _ready() -> void:
	build_map()


func build_map() -> void:
	var ts := _create_tileset()
	tile_set = ts
	clear()

	var decor_map := get_node_or_null(decor_layer_path) as TileMapLayer
	if decor_map != null:
		decor_map.tile_set = ts
		decor_map.clear()

	# --- SETOR 1 (x = 0..76): Entrada das Cavernas & Primeiros Espinhos/Estalactite ---
	_fill_ground(0, 32, 20)
	_fill_platform(20, 26, 17)
	_fill_ground(36, 54, 20)
	_fill_ceiling_anchor(38, 42, 6)
	_fill_ground(58, 76, 19)
	_fill_platform(62, 68, 16)

	# --- SETOR 2 (x = 77..162): Galerias de Mineração & Ponte Móvel ---
	_fill_ground(92, 97, 19)
	_fill_ceiling_anchor(93, 96, 6)
	_fill_ground(110, 140, 19)
	_fill_platform(114, 120, 16)
	_fill_platform(125, 133, 15)
	_fill_ground(144, 162, 20)
	_fill_ceiling_anchor(148, 152, 6)

	# --- SETOR 3 (x = 163..248): Fenda das Estalactites ---
	_fill_ground(191, 224, 18)
	_fill_ceiling_anchor(200, 204, 5)
	_fill_platform(206, 215, 15)
	_fill_ground(228, 248, 19)

	# --- SETOR 4 (x = 249..334): Câmara dos Selos Quebrados ---
	_fill_ground(270, 275, 18)
	_fill_ground(284, 314, 18)
	_fill_platform(292, 302, 15)
	_fill_ceiling_anchor(303, 306, 5)
	_fill_ground(318, 334, 19)

	# --- SETOR 5 (x = 335..415): Antecâmara do Abismo & Último Farol ---
	_fill_ground(348, 372, 18)
	_fill_platform(356, 365, 15)
	_fill_ceiling_anchor(367, 371, 5)
	_fill_ground(376, 415, 18)

	_populate_props()


func _fill_ground(x_start: int, x_end: int, surface_y: int) -> void:
	for x in range(x_start, x_end + 1):
		var pair_col: int = _pick_surface_col(x)
		set_cell(Vector2i(x, surface_y), 0, Vector2i(pair_col, 23))
		for y in range(surface_y + 1, MAP_HEIGHT):
			if y == surface_y + 1:
				set_cell(Vector2i(x, y), 0, Vector2i(pair_col, 24))
			else:
				set_cell(Vector2i(x, y), 0, Vector2i(2 + (x % 2), 2))


func _pick_surface_col(x: int) -> int:
	match x % 6:
		0:
			return 21
		1:
			return 22
		2:
			return 24
		3:
			return 25
		4:
			return 14
		_:
			return 15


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


func _fill_ceiling_anchor(x_start: int, x_end: int, y_bottom: int) -> void:
	## Pequeno bloco de rocha no teto acima das estalactites para dar apoio visual.
	for x in range(x_start, x_end + 1):
		for y in range(0, y_bottom):
			set_cell(Vector2i(x, y), 0, Vector2i(2 + (x % 2), 2))
		set_cell(Vector2i(x, y_bottom), 0, Vector2i(1 + (x % 2), 15))


func _populate_props() -> void:
	var container := get_node_or_null(props_container_path)
	if container == null:
		return

	for child in container.get_children():
		child.queue_free()

	# Paredes antigas de tijolos e cristais vermelhos (ecos dos selos na caverna).
	var brick_spots: Array[Vector2] = [
		Vector2(210, 320),
		Vector2(1840, 304),
		Vector2(3120, 288),
		Vector2(4620, 288),
		Vector2(6160, 288),
	]
	for pos in brick_spots:
		_add_prop(container, TEX_TILESET, Rect2(832, 512, 96, 64), pos, Vector2(0.85, 0.85), Color(0.82, 0.82, 0.9, 0.92))

	var crystal_block_spots: Array[Vector2] = [
		Vector2(1080, 304),
		Vector2(3420, 288),
		Vector2(5720, 288),
		Vector2(6400, 288),
	]
	for pos in crystal_block_spots:
		_add_prop(container, TEX_TILESET, Rect2(624, 768, 64, 57), pos, Vector2(0.7, 0.7), Color(0.95, 0.85, 0.9, 0.95))

	# Caixotes e vigas de madeira abandonadas.
	var crate_spots: Array[Vector2] = [
		Vector2(440, 320),
		Vector2(1980, 304),
		Vector2(3820, 304),
		Vector2(5260, 304),
	]
	for pos in crate_spots:
		_add_prop(container, TEX_TILESET, Rect2(752, 96, 43, 48), pos, Vector2(0.65, 0.65))

	var crossbeam_spots: Array[Vector2] = [
		Vector2(1790, 304),
		Vector2(3540, 288),
		Vector2(4990, 288),
	]
	for pos in crossbeam_spots:
		_add_prop(container, TEX_TILESET, Rect2(860, 96, 68, 48), pos, Vector2(0.75, 0.75))

	# Estalagmites de fundo nas formações rochosas.
	var stalagmite_spots: Array[Vector2] = [
		Vector2(140, 320),
		Vector2(780, 320),
		Vector2(1500, 304),
		Vector2(2360, 320),
		Vector2(3240, 288),
		Vector2(4360, 288),
		Vector2(5150, 304),
		Vector2(6070, 288),
	]
	for pos in stalagmite_spots:
		_add_prop(container, TEX_PROPS, Rect2(832, 48, 64, 102), pos, Vector2(0.55, 0.55), Color(0.72, 0.76, 0.86, 0.95))

	# Estalactites decorativas no teto da caverna.
	var ceiling_spots: Array[Vector2] = [
		Vector2(180, 0),
		Vector2(880, 0),
		Vector2(1380, 0),
		Vector2(2160, 0),
		Vector2(2800, 0),
		Vector2(3680, 0),
		Vector2(4220, 0),
		Vector2(4760, 0),
		Vector2(5440, 0),
		Vector2(6240, 0),
	]
	for pos in ceiling_spots:
		_add_ceiling_prop(container, TEX_PROPS, Rect2(704, 150, 90, 120), pos, Vector2(0.55, 0.55), Color(0.72, 0.76, 0.86, 0.9))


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


func _add_ceiling_prop(
	container: Node,
	tex: Texture2D,
	region: Rect2,
	ceiling_pos: Vector2,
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
	sp.position = ceiling_pos - Vector2(region.size.x * prop_scale.x * 0.5, 0.0)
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
		Vector2i(1, 15), Vector2i(2, 15),
		Vector2i(14, 23), Vector2i(15, 23),
		Vector2i(14, 24), Vector2i(15, 24),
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
