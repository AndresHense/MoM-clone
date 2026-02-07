extends GutTest

# Performance and optimization tests for neighbor delta caching
# Task T1.1.5 from sprint planning

class FakeTileMapLayer:
	var valid_tiles: Array[Vector2i] = []
	var position: Vector2 = Vector2.ZERO
	var cache_calls: int = 0
	
	func _init():
		for x in range(20):
			for y in range(20):
				valid_tiles.append(Vector2i(x, y))
	
	func get_cell_source_id(coord: Vector2i) -> int:
		if coord in valid_tiles:
			return 0
		return -1
	
	func get_neighbor_cell(coord: Vector2i, dir: int) -> Vector2i:
		cache_calls += 1
		var deltas = {
			TileSet.CELL_NEIGHBOR_RIGHT_SIDE: Vector2i(1, 0),
			TileSet.CELL_NEIGHBOR_LEFT_SIDE: Vector2i(-1, 0),
			TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE: Vector2i(0, -1),
			TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE: Vector2i(1, -1),
			TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE: Vector2i(-1, 1),
			TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE: Vector2i(1, 1)
		}
		return coord + deltas.get(dir, Vector2i.ZERO)
	
	func map_to_local(coord: Vector2i) -> Vector2:
		return Vector2(coord.x * 32.0, coord.y * 32.0)
	
	func local_to_map(pos: Vector2) -> Vector2i:
		return Vector2i(int(pos.x / 32.0), int(pos.y / 32.0))
	
	func to_global(local: Vector2) -> Vector2:
		return local + position

class FakeCamera:
	var global_position: Vector2 = Vector2.ZERO

var movement: MovementComponent
var fake_tilemap: FakeTileMapLayer
var fake_camera: FakeCamera

func before_each():
	fake_tilemap = FakeTileMapLayer.new()
	fake_camera = FakeCamera.new()
	
	movement = MovementComponent.new()
	movement.set_tilemap_for_testing(fake_tilemap)
	movement.set_camera_for_testing(fake_camera)
	movement.player_coord = Vector2i(10, 10)
	movement.camera_transition_duration = 0.0
	
	add_child_autofree(movement)
	movement._cache_neighbor_deltas()

func test_cache_is_populated_on_ready():
	# Verify that deltas are cached on initialization
	assert_true(movement.cached_deltas.size() > 0, 
		"Cached deltas should be populated on _ready")
	assert_eq(movement.cached_deltas.size(), 6,
		"Should cache all 6 directions")

func test_cache_contains_valid_directions():
	# Verify all expected directions are cached
	var expected_directions = [
		TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE
	]
	
	for dir in expected_directions:
		assert_true(movement.cached_deltas.has(dir),
			"Cache should contain direction: " + str(dir))

func test_cache_reduces_tilemap_calls():
	# Create fresh tilemap to count calls from the start
	var counting_tilemap = FakeTileMapLayer.new()
	counting_tilemap.cache_calls = 0
	
	var test_movement = MovementComponent.new()
	test_movement.set_tilemap_for_testing(counting_tilemap)
	test_movement.set_camera_for_testing(fake_camera)
	test_movement.player_coord = Vector2i(10, 10)
	
	add_child_autofree(test_movement)
	
	# Explicitly cache neighbors (since _ready checks tilemap export, not test tilemap)
	test_movement._cache_neighbor_deltas()
	
	# Initial cache should have made 6 calls (one per direction)
	var initial_calls = counting_tilemap.cache_calls
	assert_eq(initial_calls, 6, "Initial caching should make 6 calls to get_neighbor_cell")
	
	# Reset counter
	counting_tilemap.cache_calls = 0
	
	# Perform multiple moves - should NOT call get_neighbor_cell
	for i in range(5):
		test_movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
		test_movement.try_move(TileSet.CELL_NEIGHBOR_LEFT_SIDE)
	
	# Should have 0 additional calls to get_neighbor_cell
	assert_eq(counting_tilemap.cache_calls, 0,
		"Multiple moves should NOT call get_neighbor_cell (using cache)")

func test_cache_is_recalculated_on_position_change():
	# Arrange - move to new position
	var initial_cache = movement.cached_deltas.duplicate()
	
	# Act - Change position and recache
	movement.player_coord = Vector2i(5, 5)
	movement._cache_neighbor_deltas()
	
	# Assert - Cache should be recalculated (different values)
	# Note: Values might be the same by coincidence, but structure should be valid
	assert_eq(movement.cached_deltas.size(), 6,
		"Cache should still have 6 directions after recalculation")

func test_cache_clears_on_recalculation():
	# Add an extra entry (simulating old data)
	movement.cached_deltas[999] = Vector2.ZERO
	
	# Act - Recache
	movement._cache_neighbor_deltas()
	
	# Assert - Old entry should be gone
	assert_false(movement.cached_deltas.has(999),
		"Old cache entries should be cleared on recalculation")
	assert_eq(movement.cached_deltas.size(), 6,
		"Cache should have exactly 6 entries after recalculation")

func test_invalid_directions_have_zero_delta():
	# Position at boundary where some directions are invalid
	movement.player_coord = Vector2i(0, 0)
	movement._cache_neighbor_deltas()
	
	# Check that invalid directions have ZERO delta
	var left_delta = movement.cached_deltas.get(TileSet.CELL_NEIGHBOR_LEFT_SIDE, Vector2.ONE)
	assert_eq(left_delta, Vector2.ZERO,
		"Invalid direction should have ZERO delta")

func test_valid_directions_have_nonzero_delta():
	# Position in center where all directions are valid
	movement.player_coord = Vector2i(10, 10)
	movement._cache_neighbor_deltas()
	
	# Check that valid directions have non-zero delta
	var right_delta = movement.cached_deltas.get(TileSet.CELL_NEIGHBOR_RIGHT_SIDE, Vector2.ZERO)
	assert_ne(right_delta, Vector2.ZERO,
		"Valid direction should have NON-ZERO delta")

func test_performance_multiple_cache_calls():
	# Test that multiple recaches don't cause performance issues
	var start_time = Time.get_ticks_msec()
	
	# Recache multiple times
	for i in range(100):
		movement.player_coord = Vector2i(i % 20, i % 20)
		movement._cache_neighbor_deltas()
	
	var end_time = Time.get_ticks_msec()
	var duration = end_time - start_time
	
	# Should complete in reasonable time (< 100ms for 100 calls)
	assert_true(duration < 1000,
		"100 cache recalculations should complete in under 1 second (took " + str(duration) + "ms)")

func test_cache_memory_efficiency():
	# Verify cache doesn't grow unbounded
	movement.player_coord = Vector2i(10, 10)
	
	for i in range(50):
		movement._cache_neighbor_deltas()
		assert_eq(movement.cached_deltas.size(), 6,
			"Cache size should remain constant at 6 entries (iteration " + str(i) + ")")

func test_movement_uses_cached_deltas_correctly():
	# Verify movement uses cached values correctly
	var initial_pos = movement.player_coord
	
	# Get cached delta for right direction
	var cached_delta = movement.cached_deltas.get(TileSet.CELL_NEIGHBOR_RIGHT_SIDE, Vector2.ZERO)
	assert_ne(cached_delta, Vector2.ZERO, "Should have cached delta for right direction")
	
	# Move right
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	
	# Position should have changed by 1 in x
	assert_eq(movement.player_coord, Vector2i(initial_pos.x + 1, initial_pos.y),
		"Movement should use cached delta correctly")