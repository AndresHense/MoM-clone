extends GutTest

## Tests for the test map creation utility.
## The test map is a small hardcoded 10x10 map with varied terrain,
## buildings, and starting positions for all 4 kingdoms.


var test_map: MapData


func after_each() -> void:
	# RefCounted objects are automatically freed
	test_map = null


# T5.2 — Test map creation

func test_create_test_map_function_exists() -> void:
	assert_has_method(MapData, "create_test_map",
		"MapData should have static create_test_map function")


func test_test_map_has_correct_size() -> void:
	test_map = MapData.create_test_map()

	assert_eq(test_map.map_size, Vector2i(10, 10),
		"Test map should be 10x10")


func test_test_map_has_name() -> void:
	test_map = MapData.create_test_map()

	assert_eq(test_map.map_name, "Test Map",
		"Test map should have a name")


# T5.2 — Buildings on test map

func test_test_map_has_castle() -> void:
	test_map = MapData.create_test_map()

	# Find a castle on the map
	var found_castle = false
	for pos in test_map.building_positions.keys():
		var building = test_map.get_building_at(pos)
		if building.building_type == Enums.BuildingType.CASTLE:
			found_castle = true
			break

	assert_true(found_castle, "Test map should have at least one castle")


func test_test_map_has_fortress() -> void:
	test_map = MapData.create_test_map()

	# Find a fortress on the map
	var found_fortress = false
	for pos in test_map.building_positions.keys():
		var building = test_map.get_building_at(pos)
		if building.building_type == Enums.BuildingType.FORTRESS:
			found_fortress = true
			break

	assert_true(found_fortress, "Test map should have at least one fortress")


func test_test_map_has_two_towers() -> void:
	test_map = MapData.create_test_map()

	# Count towers on the map
	var tower_count = 0
	for pos in test_map.building_positions.keys():
		var building = test_map.get_building_at(pos)
		if building.building_type == Enums.BuildingType.TOWER:
			tower_count += 1

	assert_gte(tower_count, 2, "Test map should have at least 2 towers")


# T5.2 — Terrain variety on test map

func test_test_map_has_varied_terrain() -> void:
	test_map = MapData.create_test_map()

	# Check that the map has different terrain types
	var terrain_types = {}

	for y in range(test_map.map_size.y):
		for x in range(test_map.map_size.x):
			var terrain = test_map.get_terrain(Vector2i(x, y))
			terrain_types[terrain] = true

	# Should have at least 4 different terrain types
	assert_gte(terrain_types.size(), 4,
		"Test map should have at least 4 different terrain types")


func test_test_map_has_forest() -> void:
	test_map = MapData.create_test_map()

	var has_forest = false
	for y in range(test_map.map_size.y):
		for x in range(test_map.map_size.x):
			if test_map.get_terrain(Vector2i(x, y)) == TerrainData.TerrainType.FOREST:
				has_forest = true
				break
		if has_forest:
			break

	assert_true(has_forest, "Test map should have forest terrain")


func test_test_map_has_ocean() -> void:
	test_map = MapData.create_test_map()

	var has_ocean = false
	for y in range(test_map.map_size.y):
		for x in range(test_map.map_size.x):
			if test_map.get_terrain(Vector2i(x, y)) == TerrainData.TerrainType.OCEAN:
				has_ocean = true
				break
		if has_ocean:
			break

	assert_true(has_ocean, "Test map should have ocean terrain")


func test_test_map_has_mountains() -> void:
	test_map = MapData.create_test_map()

	var has_mountains = false
	for y in range(test_map.map_size.y):
		for x in range(test_map.map_size.x):
			if test_map.get_terrain(Vector2i(x, y)) == TerrainData.TerrainType.MOUNTAINS:
				has_mountains = true
				break
		if has_mountains:
			break

	assert_true(has_mountains, "Test map should have mountains terrain")


# T5.2 — Starting positions

func test_test_map_has_all_four_starting_positions() -> void:
	test_map = MapData.create_test_map()

	assert_not_null(test_map.get_starting_position(0), "Blue starting position should be set")
	assert_not_null(test_map.get_starting_position(1), "Red starting position should be set")
	assert_not_null(test_map.get_starting_position(2), "Green starting position should be set")
	assert_not_null(test_map.get_starting_position(3), "Yellow starting position should be set")


func test_starting_positions_are_on_valid_hexes() -> void:
	test_map = MapData.create_test_map()

	for kingdom in range(4):
		var pos = test_map.get_starting_position(kingdom)
		assert_true(test_map.is_valid_hex(pos),
			"Starting position for kingdom %d should be valid" % kingdom)


func test_starting_positions_are_distinct() -> void:
	test_map = MapData.create_test_map()

	var positions = []
	for kingdom in range(4):
		positions.append(test_map.get_starting_position(kingdom))

	# All positions should be unique
	for i in range(positions.size()):
		for j in range(i + 1, positions.size()):
			assert_ne(positions[i], positions[j],
				"Kingdom %d and %d should have different starting positions" % [i, j])


# T5.2 — Buildings have correct terrain

func test_castle_is_on_castle_terrain() -> void:
	test_map = MapData.create_test_map()

	# Find the castle and verify it's on CASTLE terrain
	for pos in test_map.building_positions.keys():
		var building = test_map.get_building_at(pos)
		if building.building_type == Enums.BuildingType.CASTLE:
			var terrain = test_map.get_terrain(pos)
			assert_eq(terrain, TerrainData.TerrainType.CASTLE,
				"Castle building should be on CASTLE terrain")


func test_fortress_is_on_fortress_terrain() -> void:
	test_map = MapData.create_test_map()

	# Find the fortress and verify it's on FORTRESS terrain
	for pos in test_map.building_positions.keys():
		var building = test_map.get_building_at(pos)
		if building.building_type == Enums.BuildingType.FORTRESS:
			var terrain = test_map.get_terrain(pos)
			assert_eq(terrain, TerrainData.TerrainType.FORTRESS,
				"Fortress building should be on FORTRESS terrain")


func test_towers_are_on_tower_terrain() -> void:
	test_map = MapData.create_test_map()

	# Find all towers and verify they're on TOWER terrain
	for pos in test_map.building_positions.keys():
		var building = test_map.get_building_at(pos)
		if building.building_type == Enums.BuildingType.TOWER:
			var terrain = test_map.get_terrain(pos)
			assert_eq(terrain, TerrainData.TerrainType.TOWER,
				"Tower building should be on TOWER terrain")
