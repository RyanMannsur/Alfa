@tool
class_name RuinsMapBuilder
extends TileMapLayer
## Constrói o TileSet 16x16, o terreno das Ruínas Esquecidas (Fase 2) e camadas decorativas góticas.

const TEX_TILESET := preload("res://assets/tilesets/forgotten_ruins/tileset.png")
const TEX_BRUSH := preload("res://assets/tilesets/forgotten_ruins/brush.png")
const TEX_STATUE := preload("res://assets/tilesets/forgotten_ruins/statue.png")

const MAP_WIDTH: int = 400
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

	# --- SETOR 1 (x = 0..75): Entrada das Ruínas & Primeira Plataforma Instável ---
	_fill_ground(0, 22, 20, decor_map, true)
	_fill_platform(14, 18, 17, decor_map)
	_fill_ground(25, 40, 20, decor_map, false)
	# Gap x=41..47 coberto por FallingPlatform1
	_fill_ground(48, 75, 20, decor_map, true)
	_fill_platform(56, 63, 17, decor_map)

	# --- SETOR 2 (x = 76..158): Ponte Quebrada & Plataformas Móveis ---
	# Pit x=76..90 (MovingPlatform1)
	_fill_ground(91, 96, 18, decor_map, true)
	# Pit x=97..108 (MovingPlatform2)
	_fill_ground(109, 136, 19, decor_map, true)
	_fill_platform(116, 125, 16, decor_map)
	_fill_ground(140, 158, 20, decor_map, false)

	# --- SETOR 3 (x = 159..242): Abismo das Lápides & Elevador de Pedra ---
	# Pit x=159..186 (FallingPlatforms 2..5)
	_fill_ground(187, 216, 19, decor_map, true)
	_fill_platform(197, 207, 16, decor_map)
	# Pit x=217..225 (MovingPlatform3 elevador)
	_fill_ground(226, 242, 15, decor_map, true)

	# --- SETOR 4 (x = 243..325): Claustro Sombrio ---
	_fill_ground(246, 266, 18, decor_map, true)
	_fill_platform(252, 259, 15, decor_map)
	# Pit x=267..287 (FallingPlatform6 + MovingPlatform4)
	_fill_ground(288, 294, 18, decor_map, true)
	# Pit x=295..301 (FallingPlatform7)
	_fill_ground(302, 325, 18, decor_map, false)
	_fill_platform(309, 317, 15, decor_map)

	# --- SETOR 5 (x = 326..399): Altar dos Selos & Portal ---
	_fill_ground(330, 348, 19, decor_map, false)
	# Pit x=349..358 (MovingPlatform5)
	_fill_ground(359, 399, 18, decor_map, true)
	_fill_platform(368, 376, 15, decor_map)

	_populate_props()


func _fill_ground(x_start: int, x_end: int, surface_y: int, decor_map: TileMapLayer, stone_dominant: bool) -> void:
	for x in range(x_start, x_end + 1):
		var col: int = _pick_ground_col(x, x_start, x_end, stone_dominant)
		set_cell(Vector2i(x, surface_y), 0, Vector2i(col, 6))
		for y in range(surface_y + 1, MAP_HEIGHT):
			if y == surface_y + 1:
				set_cell(Vector2i(x, y), 0, Vector2i(col, 7))
			else:
				set_cell(Vector2i(x, y), 0, Vector2i(15 + (x % 2), 12))

		if decor_map != null:
			var top_col: int = col if (col <= 13 or col >= 18) else 18 + (x % 2)
			decor_map.set_cell(Vector2i(x, surface_y - 1), 0, Vector2i(top_col, 5))
			if col >= 14 and x > x_start + 1 and x < x_end - 1 and (x % 7 == 0):
				decor_map.set_cell(Vector2i(x, surface_y - 1), 0, Vector2i(8 + (x % 6), 1))


func _pick_ground_col(x: int, x_start: int, x_end: int, stone_dominant: bool) -> int:
	if stone_dominant:
		if x == x_start:
			return 10
		if x == x_end:
			return 13
		if (x % 6) < 4:
			return 11 + (x % 2)
		return 18 + (x % 2)
	if (x % 8) == 2:
		return 11
	if (x % 8) == 3:
		return 12
	return 18 + (x % 2)


func _fill_platform(x_start: int, x_end: int, y: int, decor_map: TileMapLayer) -> void:
	for x in range(x_start, x_end + 1):
		var col: int
		if x == x_start:
			col = 4
		elif x == x_end:
			col = 11
		else:
			col = 5 + ((x - x_start - 1) % 6)
		set_cell(Vector2i(x, y), 0, Vector2i(col, 15))
		if decor_map != null:
			decor_map.set_cell(Vector2i(x, y + 1), 0, Vector2i(col, 16))


func _populate_props() -> void:
	var container := get_node_or_null(props_container_path)
	if container == null:
		return

	for child in container.get_children():
		child.queue_free()

	# Arcos de pedra em ruínas ao fundo para dar profundidade gótica.
	var arch_spots: Array[Vector2] = [
		Vector2(560, 320),
		Vector2(2040, 304),
		Vector2(3360, 304),
		Vector2(5020, 288),
	]
	for pos in arch_spots:
		_add_prop(container, TEX_TILESET, Rect2(0, 16, 160, 208), pos, Vector2(0.85, 0.85), Color(0.82, 0.84, 0.92, 0.95))

	# Grades de cemitério em setores de pedra.
	var fence_spots: Array[Vector2] = [
		Vector2(130, 320),
		Vector2(860, 320),
		Vector2(1820, 304),
		Vector2(3090, 304),
		Vector2(4020, 288),
		Vector2(5820, 288),
		Vector2(6110, 288),
	]
	for pos in fence_spots:
		_add_prop(container, TEX_TILESET, Rect2(0, 240, 64, 80), pos)

	# Pilares altos e quebrados da antiga ordem.
	var pillar_spots: Array[Vector2] = [
		Vector2(310, 320),
		Vector2(1140, 320),
		Vector2(1910, 304),
		Vector2(3230, 304),
		Vector2(3780, 240),
		Vector2(4190, 288),
		Vector2(5930, 288),
	]
	for pos in pillar_spots:
		_add_prop(container, TEX_TILESET, Rect2(256, 32, 32, 64), pos)

	var broken_pillar_spots: Array[Vector2] = [
		Vector2(480, 320),
		Vector2(1490, 288),
		Vector2(2330, 320),
		Vector2(4650, 288),
		Vector2(5360, 304),
	]
	for pos in broken_pillar_spots:
		_add_prop(container, TEX_TILESET, Rect2(160, 304, 32, 48), pos)

	# Arbustos secos e moitas sombrias.
	var shrub_spots: Array[Vector2] = [
		Vector2(440, 320),
		Vector2(1040, 320),
		Vector2(2440, 320),
		Vector2(3680, 240),
		Vector2(4900, 288),
		Vector2(5480, 304),
	]
	for pos in shrub_spots:
		_add_prop(container, TEX_TILESET, Rect2(224, 48, 32, 48), pos)

	var bush_spots: Array[Vector2] = [
		Vector2(220, 320),
		Vector2(980, 320),
		Vector2(2110, 304),
		Vector2(3400, 304),
		Vector2(5150, 288),
		Vector2(6040, 288),
	]
	for pos in bush_spots:
		_add_prop(container, TEX_BRUSH, Rect2(0, 96, 224, 96), pos, Vector2(0.55, 0.55), Color(0.9, 0.92, 0.95, 0.95))

	# Estátuas encapuzadas da antiga ordem (Salt.png) — conectam visualmente ao lore da Fase 2.
	var statue_spots: Array[Vector2] = [
		Vector2(236, 320),
		Vector2(3710, 240),
		Vector2(6200, 288),
	]
	for pos in statue_spots:
		_add_prop(container, TEX_STATUE, Rect2(0, 0, 112, 224), pos, Vector2(0.45, 0.45))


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
	# A viga de pedra em Tiles.png (linha 15) começa em y=249 (+1px abaixo do centro do tile).
	var one_way_poly := PackedVector2Array([
		Vector2(-8, 1),
		Vector2(8, 1),
		Vector2(8, 6),
		Vector2(-8, 6),
	])

	var solid_tiles: Array[Vector2i] = [
		Vector2i(15, 12), Vector2i(16, 12),
	]
	for col in range(10, 20):
		solid_tiles.append(Vector2i(col, 6))
		solid_tiles.append(Vector2i(col, 7))

	for coords in solid_tiles:
		src.create_tile(coords)
		var data: TileData = src.get_tile_data(coords, 0)
		data.set_collision_polygons_count(0, 1)
		data.set_collision_polygon_points(0, 0, full_poly)

	for col in range(4, 12):
		var coords := Vector2i(col, 15)
		src.create_tile(coords)
		var data: TileData = src.get_tile_data(coords, 0)
		data.set_collision_polygons_count(0, 1)
		data.set_collision_polygon_points(0, 0, one_way_poly)
		data.set_collision_polygon_one_way(0, 0, true)

	# Tiles decorativos sem colisão (borda superior 2.5D do chão, base da viga de pedra e tufos de grama).
	var decor_tiles: Array[Vector2i] = [
		Vector2i(10, 5), Vector2i(11, 5), Vector2i(12, 5), Vector2i(13, 5),
		Vector2i(18, 5), Vector2i(19, 5),
	]
	for col in range(4, 12):
		decor_tiles.append(Vector2i(col, 16))
	for col in range(8, 14):
		decor_tiles.append(Vector2i(col, 1))

	for coords in decor_tiles:
		src.create_tile(coords)

	return ts
