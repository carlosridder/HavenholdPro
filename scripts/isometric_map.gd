extends TileMapLayer
## IsometricMap - Manages isometric tile grid and building placement

signal tile_clicked(tile_pos, tile_type)
signal building_slot_clicked(slot_pos)

enum TileType { GRASS, FOREST, MOUNTAIN, WATER, EMPTY_LOT, BUILDING_SLOT }

@export var tile_size: Vector2 = Vector2(64, 32)
@export var grid_size: Vector2i = Vector2i(20, 20)

var building_slots: Array[Vector2i] = []
var occupied_slots: Dictionary = {}
var resource_nodes: Dictionary = {}

func _ready() -> void:
	generate_map()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_pos = get_global_mouse_position()
		var tile_pos = local_to_map(mouse_pos)
		handle_tile_click(tile_pos)

func generate_map() -> void:
	# Generate base map - placeholder implementation
	for x in range(grid_size.x):
		for y in range(grid_size.y):
			var pos = Vector2i(x, y)
			set_cell(pos, 0, Vector2i(0, 0))  # Grass base

			# Add some forests, mountains, water around edges
			var dist_from_center = Vector2(x - grid_size.x/2, y - grid_size.y/2).length()
			if dist_from_center > grid_size.x * 0.4:
				if randf() < 0.3:
					set_cell(pos, 1, Vector2i(0, 0))  # Forest
					resource_nodes[pos] = TileType.FOREST
				elif randf() < 0.2:
					set_cell(pos, 2, Vector2i(0, 0))  # Mountain
					resource_nodes[pos] = TileType.MOUNTAIN
				elif randf() < 0.15:
					set_cell(pos, 3, Vector2i(0, 0))  # Water
					resource_nodes[pos] = TileType.WATER

func handle_tile_click(tile_pos: Vector2i) -> void:
	var tile_type = get_tile_type(tile_pos)
	tile_clicked.emit(tile_pos, tile_type)

	if tile_pos in building_slots and tile_pos not in occupied_slots:
		building_slot_clicked.emit(tile_pos)

func get_tile_type(pos: Vector2i) -> TileType:
	if pos in resource_nodes:
		return resource_nodes[pos]
	if pos in building_slots:
		return TileType.BUILDING_SLOT
	return TileType.GRASS

func add_building_slot(pos: Vector2i) -> bool:
	if pos in building_slots:
		return false
	building_slots.append(pos)
	set_cell(pos, 4, Vector2i(0, 0))  # Empty lot visual
	return true

func occupy_slot(pos: Vector2i, building: Node) -> bool:
	if pos not in building_slots or pos in occupied_slots:
		return false
	occupied_slots[pos] = building
	return true

func free_slot(pos: Vector2i) -> bool:
	if pos not in occupied_slots:
		return false
	occupied_slots.erase(pos)
	return true

func is_near_resource(pos: Vector2i, resource_type: TileType, range_tiles: int = 2) -> bool:
	for node_pos in resource_nodes.keys():
		if resource_nodes[node_pos] == resource_type:
			if pos.distance_to(node_pos) <= range_tiles:
				return true
	return false

func map_to_world_pos(tile_pos: Vector2i) -> Vector2:
	return map_to_local(tile_pos)
