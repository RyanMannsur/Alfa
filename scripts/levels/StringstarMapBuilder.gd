@tool
class_name StringstarMapBuilder
extends TileMapLayer
## Constrói o TileSet 16x16, o terreno ampliado da Fase 1 e camadas decorativas ricas.

const TEX_TILESET := preload("res://assets/tilesets/stringstar_fields/tileset.png")

const MAP_WIDTH: int = 384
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

	# --- SETOR 1 (x = 0..75): Aquecimento, saltos básicos e primeiros patrulheiros ---
	_fill_ground(0, 16, 20, decor_map)
	_fill_ground(19, 30, 20, decor_map)
	_fill_platform(23, 27, 17, decor_map)
	_fill_ground(34, 54, 20, decor_map)
	_fill_platform(39, 45, 17, decor_map)
	_fill_ground(59, 75, 20, decor_map)

	# --- SETOR 2 (x = 76..155): Ponte das plataformas suspensas e 1º Demon ---
	_fill_ground(78, 82, 19, decor_map)
	_fill_platform(85, 89, 17, decor_map)
	_fill_platform(92, 97, 15, decor_map)
	_fill_platform(100, 104, 17, decor_map)
	_fill_ground(107, 128, 20, decor_map)
	_fill_platform(113, 119, 17, decor_map)
	_fill_ground(133, 154, 19, decor_map)
	_fill_ground(140, 146, 17, decor_map)

	# --- SETOR 3 (x = 156..238): Clareira dos Guardiões (arena dupla + saltos) ---
	_fill_ground(158, 194, 20, decor_map)
	_fill_platform(164, 174, 17, decor_map)
	_fill_platform(178, 188, 16, decor_map)
	_fill_ground(199, 214, 19, decor_map)
	_fill_platform(217, 220, 17, decor_map)
	_fill_platform(223, 227, 15, decor_map)
	_fill_ground(230, 237, 20, decor_map)

	# --- SETOR 4 (x = 238..317): Desfiladeiro de Precisão ---
	_fill_ground(238, 248, 20, decor_map)
	_fill_platform(251, 254, 18, decor_map)
	_fill_platform(257, 260, 16, decor_map)
	_fill_ground(263, 271, 18, decor_map)
	_fill_platform(274, 277, 16, decor_map)
	_fill_platform(280, 283, 14, decor_map)
	_fill_platform(286, 290, 16, decor_map)
	_fill_ground(293, 316, 20, decor_map)
	_fill_platform(299, 308, 17, decor_map)

	# --- SETOR 5 (x = 317..383): Santuário Final antes do Portal ---
	_fill_ground(320, 336, 19, decor_map)
	_fill_platform(336, 340, 16, decor_map)
	_fill_ground(341, 383, 18, decor_map)
	_fill_platform(351, 359, 15, decor_map)

	_populate_tree_props()


func _fill_ground(x_start: int, x_end: int, surface_y: int, decor_map: TileMapLayer) -> void:
	for x in range(x_start, x_end + 1):
		set_cell(Vector2i(x, surface_y), 0, Vector2i(x % 4, 9))
		for y in range(surface_y + 1, MAP_HEIGHT):
			if y == surface_y + 1:
				set_cell(Vector2i(x, y), 0, Vector2i(x % 4, 10))
			else:
				set_cell(Vector2i(x, y), 0, Vector2i(10 + (x % 3), 10))

		if decor_map != null:
			_place_ground_decor(decor_map, x, surface_y - 1, x_start, x_end)


func _fill_platform(x_start: int, x_end: int, y: int, decor_map: TileMapLayer) -> void:
	for x in range(x_start, x_end + 1):
		var atlas: Vector2i
		if x == x_start:
			atlas = Vector2i(5, 4)
		elif x == x_end:
			atlas = Vector2i(9, 4)
		else:
			atlas = Vector2i(6 + (x % 3), 4)
		set_cell(Vector2i(x, y), 0, atlas)

		if decor_map != null:
			if x == x_start + 1 and x_end - x_start >= 3:
				decor_map.set_cell(Vector2i(x, y + 1), 0, Vector2i(0, 2))
				decor_map.set_cell(Vector2i(x, y + 2), 0, Vector2i(0, 3))
			elif x == x_end - 1 and x_end - x_start >= 4:
				decor_map.set_cell(Vector2i(x, y + 1), 0, Vector2i(2, 2))
				decor_map.set_cell(Vector2i(x, y + 2), 0, Vector2i(2, 3))
			elif x == x_start + 2 and (x % 2 == 0):
				decor_map.set_cell(Vector2i(x, y + 1), 0, Vector2i(1, 2))


func _place_ground_decor(decor_map: TileMapLayer, x: int, y: int, x_start: int, x_end: int) -> void:
	# Evita poluir exatamente as quinas de salto.
	if x <= x_start or x >= x_end:
		return

	var mod: int = x % 17
	if mod == 3:
		decor_map.set_cell(Vector2i(x, y), 0, Vector2i(0, 4))
	elif mod == 7 and x + 1 < x_end:
		decor_map.set_cell(Vector2i(x, y), 0, Vector2i(3, 4))
		decor_map.set_cell(Vector2i(x + 1, y), 0, Vector2i(4, 4))
	elif mod == 11 and x + 1 < x_end:
		decor_map.set_cell(Vector2i(x, y), 0, Vector2i(8, 8))
		decor_map.set_cell(Vector2i(x + 1, y), 0, Vector2i(9, 8))
	elif mod == 14 and x + 1 < x_end:
		decor_map.set_cell(Vector2i(x, y - 1), 0, Vector2i(7, 6))
		decor_map.set_cell(Vector2i(x + 1, y - 1), 0, Vector2i(8, 6))
		decor_map.set_cell(Vector2i(x, y), 0, Vector2i(7, 7))
		decor_map.set_cell(Vector2i(x + 1, y), 0, Vector2i(8, 7))


func _populate_tree_props() -> void:
	var container := get_node_or_null(props_container_path)
	if container == null:
		return

	for child in container.get_children():
		child.queue_free()

	# Árvores pequenas (64x64 em 0,80) e árvores grandes (128x128 em 160,16) distribuídas pelos setores.
	var small_tree_spots: Array[Vector2] = [
		Vector2(80, 288),
		Vector2(420, 288),
		Vector2(1140, 288),
		Vector2(1840, 288),
		Vector2(2620, 288),
		Vector2(3880, 288),
		Vector2(4800, 288),
		Vector2(5220, 272),
	]
	for pos in small_tree_spots:
		var sp := Sprite2D.new()
		sp.texture = TEX_TILESET
		sp.region_enabled = true
		sp.region_rect = Rect2(0, 80, 64, 64)
		sp.position = pos
		container.add_child(sp)

	var big_tree_spots: Array[Vector2] = [
		Vector2(760, 256),
		Vector2(1960, 256),
		Vector2(2920, 256),
		Vector2(4960, 256),
		Vector2(5940, 224),
	]
	for pos in big_tree_spots:
		var sp := Sprite2D.new()
		sp.texture = TEX_TILESET
		sp.region_enabled = true
		sp.region_rect = Rect2(160, 16, 128, 128)
		sp.position = pos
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
		Vector2i(0, 9), Vector2i(1, 9), Vector2i(2, 9), Vector2i(3, 9),
		Vector2i(0, 10), Vector2i(1, 10), Vector2i(2, 10), Vector2i(3, 10),
		Vector2i(10, 10), Vector2i(11, 10), Vector2i(12, 10),
	]
	for coords in solid_tiles:
		src.create_tile(coords)
		var data: TileData = src.get_tile_data(coords, 0)
		data.set_collision_polygons_count(0, 1)
		data.set_collision_polygon_points(0, 0, full_poly)

	var platform_tiles: Array[Vector2i] = [
		Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4),
	]
	for coords in platform_tiles:
		src.create_tile(coords)
		var data: TileData = src.get_tile_data(coords, 0)
		data.set_collision_polygons_count(0, 1)
		data.set_collision_polygon_points(0, 0, one_way_poly)
		data.set_collision_polygon_one_way(0, 0, true)

	# Tiles decorativos sem colisão.
	var decor_tiles: Array[Vector2i] = [
		Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 2), Vector2i(2, 2), Vector2i(2, 3),
		Vector2i(0, 4), Vector2i(3, 4), Vector2i(4, 4),
		Vector2i(7, 6), Vector2i(8, 6), Vector2i(7, 7), Vector2i(8, 7),
		Vector2i(8, 8), Vector2i(9, 8),
	]
	for coords in decor_tiles:
		src.create_tile(coords)

	return ts
