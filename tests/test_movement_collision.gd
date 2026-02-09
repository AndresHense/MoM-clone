extends GutTest

## Tests for unit collision in movement range calculation.
## Enemy units block movement completely.
## Friendly units can be passed through but not stopped on (except buildings).


var movement_range
var test_map


func before_each() -> void:
	movement_range = MovementRange.new()
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))


func after_each() -> void:
	# RefCounted objects are automatically freed
	movement_range = null
	test_map = null


# T6.2 — Enemy unit collision

func test_enemy_unit_blocks_movement() -> void:
	var start = Vector2i(5, 5)
	var enemy_pos = Vector2i(6, 5)

	# Create enemy unit
	var enemy_units = [enemy_pos]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND,
		enemy_units,
		[]  # No friendly units
	)

	# Should NOT be able to reach enemy position
	assert_false(result.has(enemy_pos),
		"Should not reach hex occupied by enemy unit")


func test_enemy_unit_blocks_path() -> void:
	var start = Vector2i(5, 5)
	var enemy_pos = Vector2i(6, 5)
	var beyond_enemy = Vector2i(7, 5)

	# Create enemy unit blocking path
	var enemy_units = [enemy_pos]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND,
		enemy_units,
		[]
	)

	# Should not reach enemy or hexes directly beyond it in that direction
	assert_false(result.has(enemy_pos), "Should not reach enemy position")

	# Note: beyond_enemy might still be reachable via alternate paths
	# depending on map layout and mobility


func test_multiple_enemy_units_all_block() -> void:
	var start = Vector2i(5, 5)
	var enemy1 = Vector2i(6, 5)
	var enemy2 = Vector2i(5, 6)
	var enemy3 = Vector2i(4, 5)

	var enemy_units = [enemy1, enemy2, enemy3]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND,
		enemy_units,
		[]
	)

	# None of the enemy positions should be reachable
	assert_false(result.has(enemy1), "Should not reach enemy 1")
	assert_false(result.has(enemy2), "Should not reach enemy 2")
	assert_false(result.has(enemy3), "Should not reach enemy 3")


# T6.2 — Friendly unit collision

func test_friendly_unit_allows_pass_through() -> void:
	var start = Vector2i(5, 5)
	var friendly_pos = Vector2i(6, 5)
	var beyond_friendly = Vector2i(7, 5)

	# Create friendly unit (same kingdom)
	var friendly_units = [friendly_pos]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND,
		[],  # No enemy units
		friendly_units
	)

	# Should be able to reach hexes beyond friendly unit
	assert_true(result.has(beyond_friendly),
		"Should reach hexes beyond friendly unit")


func test_cannot_stop_on_friendly_unit() -> void:
	var start = Vector2i(5, 5)
	var friendly_pos = Vector2i(6, 5)

	# Create friendly unit
	var friendly_units = [friendly_pos]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND,
		[],
		friendly_units
	)

	# Should NOT be able to stop on friendly unit position
	assert_false(result.has(friendly_pos),
		"Should not stop on hex occupied by friendly unit")


func test_friendly_unit_on_building_allows_stopping() -> void:
	var start = Vector2i(5, 5)
	var tower_pos = Vector2i(6, 5)

	# Create tower and friendly unit on it
	test_map.set_terrain(tower_pos, TerrainData.TerrainType.TOWER)

	var tower = Building.new()
	tower.building_type = Enums.BuildingType.TOWER
	tower.position = tower_pos
	tower.owner_index = 0
	test_map.add_building(tower)

	var friendly_units = [tower_pos]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		10,
		TerrainData.MovementType.BIG_LAND,
		[],
		friendly_units
	)

	# Should be able to stop on building even if occupied by friendly
	assert_true(result.has(tower_pos),
		"Should be able to stop on building with friendly unit")


# T6.2 — Empty units list

func test_no_units_uses_standard_range() -> void:
	var start = Vector2i(5, 5)
	var adjacent = Vector2i(6, 5)

	var empty_units = []

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		5,
		TerrainData.MovementType.BIG_LAND,
		empty_units,
		empty_units
	)

	# With no units, should work like normal range calculation
	assert_true(result.has(adjacent), "Should reach adjacent hex with no units")


# T6.2 — Backwards compatibility

func test_original_calculate_range_still_works() -> void:
	var start = Vector2i(5, 5)
	var adjacent = Vector2i(6, 5)

	# Original method without units parameter should still work
	var result = movement_range.calculate_range(
		test_map,
		start,
		5,
		TerrainData.MovementType.BIG_LAND
	)

	assert_true(result.has(adjacent),
		"Original calculate_range method should still work")


# T6.2 — Edge cases

func test_starting_on_friendly_unit_works() -> void:
	var start = Vector2i(5, 5)
	var friendly_pos = Vector2i(6, 5)

	# Friendly unit at starting position
	var friendly_units = [start, friendly_pos]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		5,
		TerrainData.MovementType.BIG_LAND,
		[],
		friendly_units
	)

	# Starting position should always be included
	assert_true(result.has(start), "Should include starting position")

	# Should not be able to stop on other friendly unit
	assert_false(result.has(friendly_pos), "Should not stop on friendly unit")


func test_enemy_at_starting_position_handled() -> void:
	var start = Vector2i(5, 5)

	# Enemy at starting position (shouldn't happen in real game but test edge case)
	var enemy_units = [start]

	var result = movement_range.calculate_range_with_units(
		test_map,
		start,
		5,
		TerrainData.MovementType.BIG_LAND,
		enemy_units,
		[]
	)

	# Should still include starting position
	assert_true(result.has(start),
		"Starting position should be included even if marked as enemy")
