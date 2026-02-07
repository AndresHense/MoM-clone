extends GutTest

class FakeTileMapLayer:
	var valid_tiles: Array[Vector2i] = []
	var invalid_tiles: Array[Vector2i] = []
	var position: Vector2 = Vector2.ZERO
	
	func _init():
		# Setup a small valid tile area
		for x in range(5):
			for y in range(5):
				valid_tiles.append(Vector2i(x, y))
		
		# Some invalid coordinates outside the valid area
		invalid_tiles = [
			Vector2i(-1, -1),
			Vector2i(5, 5),
			Vector2i(10, 10),
			Vector2i(-5, 0)
		]
	
	func get_cell_source_id(coord: Vector2i) -> int:
		if coord in valid_tiles:
			return 0  # Valid tile
		else:
			return -1  # Invalid tile (no source)
	
	func get_neighbor_cell(coord: Vector2i, dir: int) -> Vector2i:
		# Simple neighbor calculation for testing
		var deltas = {
			TileSet.CELL_NEIGHBOR_RIGHT_SIDE: Vector2i(1, 0),
			TileSet.CELL_NEIGHBOR_LEFT_SIDE: Vector2i(-1, 0),
			TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE: Vector2i(0, -1),
			TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE: Vector2i(1, -1),
			TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE: Vector2i(-1, 1),
			TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE: Vector2i(1, 1)
		}
		var delta = deltas.get(dir, Vector2i.ZERO)
		return coord + delta
	
	func map_to_local(coord: Vector2i) -> Vector2:
		return Vector2(coord.x * 32.0, coord.y * 32.0)
	
	func local_to_map(pos: Vector2) -> Vector2i:
		return Vector2i(int(pos.x / 32.0), int(pos.y / 32.0))
	
	func to_global(local: Vector2) -> Vector2:
		return local

class FakeCamera:
	var global_position: Vector2 = Vector2.ZERO

class FakeViewport:
	var visible_rect: Rect2 = Rect2(0, 0, 800, 600)
	
	func get_visible_rect() -> Rect2:
		return visible_rect

var movement: MovementComponent
var fake_tilemap: FakeTileMapLayer
var fake_camera: FakeCamera

func before_each():
	fake_tilemap = FakeTileMapLayer.new()
	fake_camera = FakeCamera.new()
	
	movement = MovementComponent.new()
	# Use testing interface to inject test doubles
	movement.set_tilemap_for_testing(fake_tilemap)
	movement.set_camera_for_testing(fake_camera)
	movement.player_coord = Vector2i(2, 2)  # Start in center of valid area
	
	# Mock viewport - skip set_viewport as it doesn't exist
	# The viewport will be mocked through get_viewport() override if needed
	
	add_child_autofree(movement)
	
	# Manually cache neighbor deltas after setting up the fake tilemap
	movement._cache_neighbor_deltas()

func test_movement_should_prevent_invalid_tile_access():
	# Arrange: Position player near boundary
	movement.player_coord = Vector2i(4, 4)  # Edge of valid area
	movement._cache_neighbor_deltas()
	
	var initial_coord = movement.player_coord
	
	# Act: Try to move to invalid tile (right side, goes to 5,4)
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	
	# Assert: Position should not change (boundary validation should prevent move)
	assert_eq(movement.player_coord, initial_coord, "Should not move to invalid tile at (5,4)")

func test_movement_should_allow_valid_tile_access():
	# Arrange: Position player with valid move available
	movement.player_coord = Vector2i(2, 2)  # Center of valid area
	movement._cache_neighbor_deltas()
	
	var initial_coord = movement.player_coord
	var expected_coord = Vector2i(3, 2)  # Move right
	
	# Act: Try to move to valid tile
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	
	# Assert: Position should change to valid tile
	assert_eq(movement.player_coord, expected_coord, "Should move to valid tile at (3,2)")

func test_movement_should_handle_boundary_from_all_directions():
	# Test each direction from boundary positions
	var test_cases = [
		{
			"start": Vector2i(0, 2),
			"direction": TileSet.CELL_NEIGHBOR_LEFT_SIDE,
			"should_move": false,
			"description": "left boundary should prevent left move"
		},
		{
			"start": Vector2i(4, 2),
			"direction": TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
			"should_move": false,
			"description": "right boundary should prevent right move"
		},
		{
			"start": Vector2i(2, 0),
			"direction": TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE,
			"should_move": false,
			"description": "top boundary should prevent up-left move"
		},
		{
			"start": Vector2i(2, 4),
			"direction": TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE,
			"should_move": false,
			"description": "bottom boundary should prevent down-left move"
		}
	]
	
	for case in test_cases:
		movement.player_coord = case.start
		movement._cache_neighbor_deltas()
		var initial_coord = movement.player_coord
		
		movement.try_move(case.direction)
		
		if case.should_move:
			assert_ne(movement.player_coord, initial_coord, case.description)
		else:
			assert_eq(movement.player_coord, initial_coord, case.description)