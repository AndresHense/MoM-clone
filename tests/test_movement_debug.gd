extends GutTest

# Simple debug test for movement

class SimpleFakeTileMap:
	func get_cell_source_id(coord: Vector2i) -> int:
		# Only (2,2) and (3,2) are valid
		if coord == Vector2i(2, 2) or coord == Vector2i(3, 2):
			return 0
		return -1
	
	func get_neighbor_cell(coord: Vector2i, dir: int) -> Vector2i:
		if dir == TileSet.CELL_NEIGHBOR_RIGHT_SIDE:
			return Vector2i(coord.x + 1, coord.y)
		return coord
	
	func map_to_local(coord: Vector2i) -> Vector2:
		return Vector2(coord.x * 32.0, coord.y * 32.0)
	
	func local_to_map(pos: Vector2) -> Vector2i:
		return Vector2i(int(pos.x / 32.0), int(pos.y / 32.0))
	
	func to_global(local: Vector2) -> Vector2:
		return local

func test_simple_movement():
	var movement = MovementComponent.new()
	var fake_tilemap = SimpleFakeTileMap.new()
	
	movement.set_tilemap_for_testing(fake_tilemap)
	movement.player_coord = Vector2i(2, 2)
	
	add_child_autofree(movement)
	
	# Cache deltas
	movement._cache_neighbor_deltas()
	
	# Check if delta was cached
	assert_true(movement.cached_deltas.has(TileSet.CELL_NEIGHBOR_RIGHT_SIDE), 
		"Should have cached delta for RIGHT_SIDE")
	
	# Check delta value
	var delta = movement.cached_deltas[TileSet.CELL_NEIGHBOR_RIGHT_SIDE]
	assert_ne(delta, Vector2.ZERO, "Delta should not be zero for valid neighbor")
	
	# Try to move
	movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	
	# Should have moved to (3, 2)
	assert_eq(movement.player_coord, Vector2i(3, 2), 
		"Should move to (3, 2)")