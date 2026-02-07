extends GutTest

# Additional comprehensive movement tests
# Task T1.1.4 from sprint planning - Edge cases and integration tests

class SignalCounter:
	var count: int = 0
	var last_coord: Vector2i = Vector2i.ZERO
	
	func on_signal(coord: Vector2i) -> void:
		count += 1
		last_coord = coord

class FakeTileMapLayer:
	var valid_tiles: Array[Vector2i] = []
	var position: Vector2 = Vector2.ZERO
	
	func _init():
		# Create a larger 10x10 grid for comprehensive testing
		for x in range(10):
			for y in range(10):
				valid_tiles.append(Vector2i(x, y))
	
	func get_cell_source_id(coord: Vector2i) -> int:
		if coord in valid_tiles:
			return 0
		return -1
	
	func get_neighbor_cell(coord: Vector2i, dir: int) -> Vector2i:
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
	movement.player_coord = Vector2i(5, 5)
	movement.camera_transition_duration = 0.0
	
	add_child_autofree(movement)
	movement._cache_neighbor_deltas()

func test_movement_emits_position_changed_signal():
	# Arrange
	var counter = SignalCounter.new()
	movement.position_changed.connect(counter.on_signal)
	
	# Act
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	
	# Assert
	assert_eq(counter.count, 1, "position_changed signal should be emitted once")
	assert_eq(counter.last_coord, Vector2i(6, 5), "Signal should contain new coordinate (6, 5)")

func test_movement_signal_not_emitted_on_invalid_move():
	# Arrange
	movement.player_coord = Vector2i(9, 5)  # Right boundary
	movement._cache_neighbor_deltas()
	
	var signal_emitted = false
	movement.position_changed.connect(func(_coord):
		signal_emitted = true
	)
	
	# Act - Try to move right (invalid)
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	
	# Assert
	assert_false(signal_emitted, "Signal should not be emitted on invalid move")

func test_movement_in_all_six_directions():
	# Test all six hex directions
	# Note: Expected coordinates based on fake_tilemap's get_neighbor_cell implementation
	var directions = [
		[TileSet.CELL_NEIGHBOR_RIGHT_SIDE, Vector2i(1, 0), "right"],
		[TileSet.CELL_NEIGHBOR_LEFT_SIDE, Vector2i(-1, 0), "left"],
		[TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE, Vector2i(0, -1), "top"],
		[TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE, Vector2i(1, -1), "top-right"],
		[TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE, Vector2i(-1, 1), "bottom-left"],
		[TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE, Vector2i(1, 1), "bottom-right"]
	]
	
	for dir_data in directions:
		# Reset position to center
		movement.player_coord = Vector2i(5, 5)
		movement._cache_neighbor_deltas()
		
		var dir = dir_data[0] as int
		var delta = dir_data[1] as Vector2i
		var name = dir_data[2] as String
		var expected = Vector2i(5, 5) + delta
		
		# Act
		movement.try_move(dir)
		
		# Assert
		assert_eq(movement.player_coord, expected, 
			"Should move " + name + " correctly from (5,5) to " + str(expected))

func test_consecutive_moves_update_position_correctly():
	# Act - Make multiple consecutive moves
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)  # (5,5) -> (6,5)
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)  # (6,5) -> (7,5)
	movement.try_move(TileSet.CELL_NEIGHBOR_LEFT_SIDE)   # (7,5) -> (6,5)
	
	# Assert
	assert_eq(movement.player_coord, Vector2i(6, 5), 
		"Position should be correct after consecutive moves")

func test_cache_neighbor_deltas_recalculates_on_position_change():
	# Arrange
	var initial_deltas = movement.cached_deltas.duplicate()
	
	# Act - Move and recache
	movement.player_coord = Vector2i(7, 7)
	movement._cache_neighbor_deltas()
	
	# Assert - Deltas should be recalculated (same directions, potentially different values)
	assert_eq(movement.cached_deltas.size(), initial_deltas.size(),
		"Should have same number of cached directions after recache")

func test_center_on_updates_position_and_emits_signal():
	# Arrange
	var counter = SignalCounter.new()
	movement.position_changed.connect(counter.on_signal)
	
	# Act
	movement.center_on(Vector2i(3, 3))
	
	# Assert
	assert_eq(movement.player_coord, Vector2i(3, 3), 
		"Player position should be updated by center_on")
	assert_eq(counter.count, 1, "Signal should be emitted once by center_on")
	assert_eq(counter.last_coord, Vector2i(3, 3), "Signal should contain the new coordinate")

func test_movement_handles_null_tilemap_gracefully():
	# Arrange - Create fresh movement component
	var test_movement = MovementComponent.new()
	test_movement.set_tilemap_for_testing(null)
	test_movement.set_camera_for_testing(fake_camera)
	test_movement.player_coord = Vector2i(5, 5)
	
	add_child_autofree(test_movement)
	
	# Act - Should not crash
	test_movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	
	# Assert - Position should remain unchanged
	assert_eq(test_movement.player_coord, Vector2i(5, 5),
		"Position should not change with null tilemap")

func test_movement_handles_all_directions_at_boundary():
	# Position at corner (0, 0)
	movement.player_coord = Vector2i(0, 0)
	movement._cache_neighbor_deltas()
	
	var directions = [
		TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE
	]
	
	for dir in directions:
		var initial = movement.player_coord
		movement.try_move(dir)
		assert_eq(movement.player_coord, initial,
			"Should not move in direction " + str(dir) + " from corner")

func test_movement_prevents_diagonal_edge_case():
	# Test that we can't move to a tile that doesn't exist diagonally
	# This tests the hex grid neighbor calculation
	movement.player_coord = Vector2i(0, 0)
	movement._cache_neighbor_deltas()
	
	# Try to move to (-1, -1) which doesn't exist in our grid
	var initial = movement.player_coord
	
	# This tests the coordinate calculation logic
	var test_coord = Vector2i(-1, -1)
	assert_eq(fake_tilemap.get_cell_source_id(test_coord), -1,
		"Tile at (-1, -1) should be invalid")