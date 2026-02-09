extends GutTest

## Tests for MapData - the hex map grid structure.
## MapData stores terrain types, building positions, and starting positions
## for each kingdom on a hexagonal grid.


var map_data


func after_each() -> void:
	# RefCounted objects are automatically freed
	map_data = null


# T5.1 — Map data structure basics

func test_map_data_class_exists() -> void:
	map_data = MapData.new()
	assert_not_null(map_data, "MapData class should exist")


func test_map_has_name_property() -> void:
	map_data = MapData.new()
	assert_true(map_data.get("map_name") != null, "Should have map_name property")


func test_map_has_size_property() -> void:
	map_data = MapData.new()
	assert_true(map_data.get("map_size") != null, "Should have map_size property")


func test_map_has_get_terrain_method() -> void:
	map_data = MapData.new()
	assert_has_method(map_data, "get_terrain", "Should have get_terrain method")


func test_map_has_is_valid_hex_method() -> void:
	map_data = MapData.new()
	assert_has_method(map_data, "is_valid_hex", "Should have is_valid_hex method")


func test_map_has_building_positions_property() -> void:
	map_data = MapData.new()
	assert_true(map_data.get("building_positions") != null,
		"Should have building_positions property")


func test_map_has_starting_positions_property() -> void:
	map_data = MapData.new()
	assert_true(map_data.get("starting_positions") != null,
		"Should have starting_positions property")


# T5.1 — Map initialization

func test_create_map_with_size() -> void:
	map_data = MapData.new()
	map_data.initialize("Test Map", Vector2i(10, 8))

	assert_eq(map_data.map_name, "Test Map", "Should set map name")
	assert_eq(map_data.map_size, Vector2i(10, 8), "Should set map size")


func test_terrain_grid_initialized_to_plains() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(5, 5))

	# All terrain should default to PLAIN
	for y in range(5):
		for x in range(5):
			var terrain = map_data.get_terrain(Vector2i(x, y))
			assert_eq(terrain, TerrainData.TerrainType.PLAIN,
				"Default terrain should be PLAIN at (%d, %d)" % [x, y])


# T5.1 — Terrain lookup

func test_get_terrain_returns_correct_type() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(3, 3))

	# Set a specific terrain
	map_data.set_terrain(Vector2i(1, 1), TerrainData.TerrainType.FOREST)

	assert_eq(map_data.get_terrain(Vector2i(1, 1)), TerrainData.TerrainType.FOREST,
		"Should return FOREST at position (1, 1)")


func test_get_terrain_with_multiple_types() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(4, 4))

	# Set different terrains
	map_data.set_terrain(Vector2i(0, 0), TerrainData.TerrainType.CASTLE)
	map_data.set_terrain(Vector2i(1, 1), TerrainData.TerrainType.OCEAN)
	map_data.set_terrain(Vector2i(2, 2), TerrainData.TerrainType.MOUNTAINS)
	map_data.set_terrain(Vector2i(3, 3), TerrainData.TerrainType.DESERT)

	assert_eq(map_data.get_terrain(Vector2i(0, 0)), TerrainData.TerrainType.CASTLE)
	assert_eq(map_data.get_terrain(Vector2i(1, 1)), TerrainData.TerrainType.OCEAN)
	assert_eq(map_data.get_terrain(Vector2i(2, 2)), TerrainData.TerrainType.MOUNTAINS)
	assert_eq(map_data.get_terrain(Vector2i(3, 3)), TerrainData.TerrainType.DESERT)


# T5.1 — Hex validation

func test_is_valid_hex_returns_true_for_valid_positions() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	assert_true(map_data.is_valid_hex(Vector2i(0, 0)), "Top-left should be valid")
	assert_true(map_data.is_valid_hex(Vector2i(5, 5)), "Middle should be valid")
	assert_true(map_data.is_valid_hex(Vector2i(9, 9)), "Bottom-right should be valid")


func test_is_valid_hex_returns_false_for_out_of_bounds() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	assert_false(map_data.is_valid_hex(Vector2i(-1, 0)), "Negative X should be invalid")
	assert_false(map_data.is_valid_hex(Vector2i(0, -1)), "Negative Y should be invalid")
	assert_false(map_data.is_valid_hex(Vector2i(10, 5)), "X >= width should be invalid")
	assert_false(map_data.is_valid_hex(Vector2i(5, 10)), "Y >= height should be invalid")
	assert_false(map_data.is_valid_hex(Vector2i(100, 100)), "Far out of bounds should be invalid")


func test_get_terrain_returns_invalid_for_out_of_bounds() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(5, 5))

	# Out of bounds should return -1 (invalid)
	assert_eq(map_data.get_terrain(Vector2i(-1, 0)), -1, "Should return -1 for out of bounds")
	assert_eq(map_data.get_terrain(Vector2i(10, 10)), -1, "Should return -1 for out of bounds")


# T5.1 — Building positions

func test_add_building_position() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	var castle_pos = Vector2i(5, 5)
	var building = Building.new()
	building.building_type = Enums.BuildingType.CASTLE
	building.position = castle_pos
	building.owner_index = 0

	map_data.add_building(building)

	assert_true(map_data.building_positions.has(castle_pos),
		"Should have building at position")
	assert_eq(map_data.building_positions[castle_pos], building,
		"Should store correct building reference")


func test_get_building_at_position() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	var tower_pos = Vector2i(3, 7)
	var tower = Building.new()
	tower.building_type = Enums.BuildingType.TOWER
	tower.position = tower_pos
	tower.owner_index = -1  # Neutral

	map_data.add_building(tower)

	var result = map_data.get_building_at(tower_pos)
	assert_eq(result, tower, "Should return correct building")


func test_get_building_at_empty_position_returns_null() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	var result = map_data.get_building_at(Vector2i(5, 5))
	assert_null(result, "Should return null when no building at position")


func test_multiple_buildings_on_map() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(20, 20))

	var castle = Building.new()
	castle.building_type = Enums.BuildingType.CASTLE
	castle.position = Vector2i(10, 10)
	castle.owner_index = 0

	var fortress = Building.new()
	fortress.building_type = Enums.BuildingType.FORTRESS
	fortress.position = Vector2i(5, 5)
	fortress.owner_index = 1

	var tower = Building.new()
	tower.building_type = Enums.BuildingType.TOWER
	tower.position = Vector2i(15, 15)
	tower.owner_index = -1

	map_data.add_building(castle)
	map_data.add_building(fortress)
	map_data.add_building(tower)

	assert_eq(map_data.building_positions.size(), 3, "Should have 3 buildings")
	assert_eq(map_data.get_building_at(Vector2i(10, 10)), castle)
	assert_eq(map_data.get_building_at(Vector2i(5, 5)), fortress)
	assert_eq(map_data.get_building_at(Vector2i(15, 15)), tower)


# T5.1 — Starting positions

func test_set_starting_position_for_kingdom() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	map_data.set_starting_position(0, Vector2i(1, 1))  # Blue

	assert_true(map_data.starting_positions.has(0),
		"Should have starting position for kingdom 0")
	assert_eq(map_data.starting_positions[0], Vector2i(1, 1),
		"Should store correct position")


func test_get_starting_position_for_kingdom() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	map_data.set_starting_position(2, Vector2i(8, 8))  # Green

	var pos = map_data.get_starting_position(2)
	assert_eq(pos, Vector2i(8, 8), "Should return correct starting position")


func test_get_starting_position_returns_null_if_not_set() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(10, 10))

	var pos = map_data.get_starting_position(3)
	assert_null(pos, "Should return null if starting position not set")


func test_all_four_kingdoms_starting_positions() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(20, 20))

	# Set starting positions for all 4 kingdoms
	map_data.set_starting_position(0, Vector2i(2, 2))   # Blue
	map_data.set_starting_position(1, Vector2i(17, 2))  # Red
	map_data.set_starting_position(2, Vector2i(2, 17))  # Green
	map_data.set_starting_position(3, Vector2i(17, 17)) # Yellow

	assert_eq(map_data.starting_positions.size(), 4, "Should have 4 starting positions")
	assert_eq(map_data.get_starting_position(0), Vector2i(2, 2))
	assert_eq(map_data.get_starting_position(1), Vector2i(17, 2))
	assert_eq(map_data.get_starting_position(2), Vector2i(2, 17))
	assert_eq(map_data.get_starting_position(3), Vector2i(17, 17))


# T5.1 — Edge cases

func test_zero_size_map_is_invalid() -> void:
	map_data = MapData.new()
	map_data.initialize("Empty", Vector2i(0, 0))

	assert_false(map_data.is_valid_hex(Vector2i(0, 0)),
		"Zero-size map should have no valid hexes")


func test_set_terrain_out_of_bounds_does_nothing() -> void:
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(5, 5))

	# Try to set terrain out of bounds (should not crash)
	map_data.set_terrain(Vector2i(10, 10), TerrainData.TerrainType.OCEAN)

	# Verify it didn't somehow corrupt the map
	assert_eq(map_data.get_terrain(Vector2i(0, 0)), TerrainData.TerrainType.PLAIN,
		"Valid positions should still work after invalid set")
