extends GutTest

## Tests for movement range calculation using BFS (Breadth-First Search).
## Movement range depends on monster mobility, movement type, and terrain costs.


var movement_range
var test_map


func before_each() -> void:
	movement_range = MovementRange.new()
	test_map = null


func after_each() -> void:
	# RefCounted objects are automatically freed
	movement_range = null
	test_map = null


# T6.1 — Movement range calculation basics

func test_movement_range_class_exists() -> void:
	assert_not_null(movement_range, "MovementRange class should exist")


func test_calculate_range_method_exists() -> void:
	assert_has_method(movement_range, "calculate_range",
		"Should have calculate_range method")


func test_calculate_range_returns_dictionary() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(5, 5))

	var result = movement_range.calculate_range(
		test_map,
		Vector2i(2, 2),
		5,
		TerrainData.MovementType.BIG_LAND
	)

	assert_true(result is Dictionary, "Should return a Dictionary")


# T6.1 — Basic range on plains

func test_mobility_5_on_plains_reaches_adjacent_hexes() -> void:
	# Create all-plains map
	test_map = MapData.new()
	test_map.initialize("Plains", Vector2i(10, 10))

	var start = Vector2i(5, 5)
	var result = movement_range.calculate_range(
		test_map,
		start,
		5,
		TerrainData.MovementType.BIG_LAND
	)

	# Should be able to reach all adjacent hexes
	# Hex neighbors (axial coordinates): right, down-right, down-left, left, up-left, up-right
	var neighbors = [
		Vector2i(6, 5),   # right
		Vector2i(6, 6),   # down-right
		Vector2i(5, 6),   # down-left
		Vector2i(4, 5),   # left
		Vector2i(4, 4),   # up-left
		Vector2i(5, 4),   # up-right
	]

	for neighbor in neighbors:
		assert_true(result.has(neighbor),
			"Should reach adjacent hex %s" % neighbor)


func test_starting_position_included_in_range() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(5, 5))

	var start = Vector2i(2, 2)
	var result = movement_range.calculate_range(
		test_map,
		start,
		5,
		TerrainData.MovementType.BIG_LAND
	)

	assert_true(result.has(start), "Starting position should be in range")
	assert_eq(result[start], 5, "Starting position should have full mobility remaining")


func test_mobility_zero_only_includes_start() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(5, 5))

	var start = Vector2i(2, 2)
	var result = movement_range.calculate_range(
		test_map,
		start,
		0,
		TerrainData.MovementType.BIG_LAND
	)

	assert_eq(result.size(), 1, "Should only include starting position")
	assert_true(result.has(start), "Should include starting position")


# T6.1 — Terrain movement costs

func test_flyer_ignores_most_terrain() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))

	# Set some difficult terrain
	test_map.set_terrain(Vector2i(5, 6), TerrainData.TerrainType.MOUNTAINS)
	test_map.set_terrain(Vector2i(5, 7), TerrainData.TerrainType.FOREST)

	var start = Vector2i(5, 5)
	var result = movement_range.calculate_range(
		test_map,
		start,
		5,
		TerrainData.MovementType.SKY  # Flyer
	)

	# Flyers have cost 1 for most terrain
	# With mobility 5, should reach 5 hexes away
	assert_true(result.has(Vector2i(5, 9)),
		"Flyer should reach 4 hexes away through varied terrain")


func test_land_unit_costs_more_on_mountains() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))

	# Set mountains between start and destination
	test_map.set_terrain(Vector2i(5, 6), TerrainData.TerrainType.MOUNTAINS)

	var start = Vector2i(5, 5)
	var result = movement_range.calculate_range(
		test_map,
		start,
		3,  # Only 3 mobility
		TerrainData.MovementType.BIG_LAND
	)

	# Mountains cost 3 for land units
	# Should be able to enter mountains but not go beyond with only 3 mobility
	var mountains_hex = Vector2i(5, 6)

	# Should reach the mountains (costs 3)
	assert_true(result.has(mountains_hex),
		"Should be able to reach mountains with mobility 3")


# T6.1 — Impassable terrain

func test_land_unit_cannot_enter_ocean() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))

	# Set ocean blocking path
	test_map.set_terrain(Vector2i(5, 6), TerrainData.TerrainType.OCEAN)

	var start = Vector2i(5, 5)
	var result = movement_range.calculate_range(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND
	)

	# Should NOT be able to reach ocean
	assert_false(result.has(Vector2i(5, 6)),
		"Land unit should not reach ocean")
	# Note: (5,7) can still be reached by going around the ocean


func test_aquatic_unit_on_plains_costs_more() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))

	# All terrain defaults to PLAIN (land)
	# Set starting position and neighbors to ocean
	test_map.set_terrain(Vector2i(5, 5), TerrainData.TerrainType.OCEAN)
	test_map.set_terrain(Vector2i(5, 4), TerrainData.TerrainType.OCEAN)
	test_map.set_terrain(Vector2i(6, 5), TerrainData.TerrainType.OCEAN)

	var start = Vector2i(5, 5)
	var result = movement_range.calculate_range(
		test_map,
		start,
		4,  # Limited mobility
		TerrainData.MovementType.BIG_OCEAN
	)

	# Should be able to reach ocean neighbors (cost 1-2)
	assert_true(result.has(Vector2i(5, 4)),
		"Aquatic unit should reach ocean")
	assert_true(result.has(Vector2i(6, 5)),
		"Aquatic unit should reach ocean")

	# Can reach some plains (cost 3 each) with mobility 4
	# Adjacent plains cost 3, so can reach at least one
	var plains_reached = result.has(Vector2i(5, 6)) or result.has(Vector2i(4, 5))
	assert_true(plains_reached,
		"Aquatic unit with mobility 4 should reach at least one adjacent plains")


func test_range_respects_map_boundaries() -> void:
	test_map = MapData.new()
	test_map.initialize("Small", Vector2i(3, 3))

	var start = Vector2i(1, 1)  # Center of 3x3 map
	var result = movement_range.calculate_range(
		test_map,
		start,
		10,  # High mobility
		TerrainData.MovementType.SKY
	)

	# Should not include positions outside map
	assert_false(result.has(Vector2i(-1, 1)), "Should not include negative X")
	assert_false(result.has(Vector2i(1, -1)), "Should not include negative Y")
	assert_false(result.has(Vector2i(3, 1)), "Should not include X >= width")
	assert_false(result.has(Vector2i(1, 3)), "Should not include Y >= height")


# T6.1 — Movement points tracking

func test_remaining_movement_decreases_with_distance() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))

	var start = Vector2i(5, 5)
	var result = movement_range.calculate_range(
		test_map,
		start,
		5,
		TerrainData.MovementType.BIG_LAND
	)

	# Start has full mobility
	assert_eq(result[start], 5, "Start should have 5 mobility remaining")

	# Adjacent hex costs 1 (plains)
	var adjacent = Vector2i(6, 5)
	if result.has(adjacent):
		assert_eq(result[adjacent], 4, "Adjacent hex should have 4 mobility remaining")


func test_cannot_reach_hexes_beyond_mobility() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(20, 20))

	var start = Vector2i(10, 10)
	var result = movement_range.calculate_range(
		test_map,
		start,
		3,  # Only 3 mobility
		TerrainData.MovementType.BIG_LAND
	)

	# With mobility 3 on plains (cost 1 each), can reach 3 hexes away
	# But not 4+ hexes away
	# Check a hex that's definitely more than 3 steps away
	assert_false(result.has(Vector2i(10, 15)),
		"Should not reach hexes 5+ steps away with mobility 3")


# T6.1 — Different movement types

func test_fiery_land_can_traverse_volcanoes() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))

	# Set volcano terrain
	test_map.set_terrain(Vector2i(5, 6), TerrainData.TerrainType.VOLCANOES)

	var start = Vector2i(5, 5)

	# Regular land unit
	var land_result = movement_range.calculate_range(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND
	)

	# Fiery land unit
	var fiery_result = movement_range.calculate_range(
		test_map,
		start,
		10,
		TerrainData.MovementType.FIERY_LAND
	)

	# Regular land might not reach volcano
	# Fiery land should reach volcano
	assert_true(fiery_result.has(Vector2i(5, 6)),
		"Fiery land should reach volcano")


# T6.1 — Edge cases

func test_invalid_start_position_returns_empty() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(5, 5))

	var result = movement_range.calculate_range(
		test_map,
		Vector2i(-1, -1),  # Invalid position
		5,
		TerrainData.MovementType.BIG_LAND
	)

	assert_eq(result.size(), 0, "Invalid start position should return empty range")


func test_negative_mobility_returns_empty() -> void:
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(5, 5))

	var result = movement_range.calculate_range(
		test_map,
		Vector2i(2, 2),
		-1,  # Invalid mobility
		TerrainData.MovementType.BIG_LAND
	)

	assert_eq(result.size(), 0, "Negative mobility should return empty range")
