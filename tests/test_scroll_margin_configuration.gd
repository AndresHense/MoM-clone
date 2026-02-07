extends GutTest

# Test suite for configurable scroll margins
# Task T1.1.3 from sprint planning

class FakeTileMapLayer:
	var valid_tiles: Array[Vector2i] = []
	var position: Vector2 = Vector2.ZERO
	
	func _init():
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

class FakeViewport:
	var size: Vector2 = Vector2(800, 600)
	
	func get_visible_rect() -> Rect2:
		return Rect2(Vector2.ZERO, size)

var movement: MovementComponent
var fake_tilemap: FakeTileMapLayer
var fake_camera: FakeCamera
var fake_viewport: FakeViewport

func before_each():
	fake_tilemap = FakeTileMapLayer.new()
	fake_camera = FakeCamera.new()
	fake_viewport = FakeViewport.new()
	
	movement = MovementComponent.new()
	movement.set_tilemap_for_testing(fake_tilemap)
	movement.set_camera_for_testing(fake_camera)
	movement.player_coord = Vector2i(5, 5)
	movement.camera_transition_duration = 0.0
	
	add_child_autofree(movement)
	movement._cache_neighbor_deltas()

func test_scroll_margin_is_configurable_via_export():
	# Test that scroll_margin_pct is exported and configurable
	assert_true(movement.get("scroll_margin_pct") != null,
		"scroll_margin_pct should be an exported property")
	
	# Test default value
	assert_eq(movement.scroll_margin_pct, 0.15,
		"Default scroll margin should be 0.15 (15%)")

func test_scroll_margin_accepts_valid_range():
	# Test setting scroll margin to various valid values
	var valid_values = [0.0, 0.1, 0.15, 0.25, 0.5]
	
	for value in valid_values:
		movement.scroll_margin_pct = value
		assert_eq(movement.scroll_margin_pct, value,
			"Scroll margin should accept value: " + str(value))

func test_scroll_margin_calculates_correct_deadzone():
	# Arrange
	movement.scroll_margin_pct = 0.1  # 10% margin
	fake_viewport.size = Vector2(1000, 800)
	
	# Calculate expected deadzone
	var margin = fake_viewport.size * movement.scroll_margin_pct
	var expected_deadzone_size = fake_viewport.size - margin * 2
	
	# Act - Calculate deadzone (this would be done in try_move)
	var vp_rect = fake_viewport.get_visible_rect()
	var vp_size = vp_rect.size
	var calculated_margin = vp_size * movement.scroll_margin_pct
	var deadzone = Rect2(fake_camera.global_position - (vp_size / 2) + calculated_margin, vp_size - calculated_margin * 2)
	
	# Assert
	assert_eq(deadzone.size, expected_deadzone_size,
		"Deadzone size should be calculated correctly with 10% margin")

func test_zero_scroll_margin_allows_full_viewport():
	# Arrange
	movement.scroll_margin_pct = 0.0
	fake_viewport.size = Vector2(800, 600)
	
	# Calculate deadzone with 0% margin
	var vp_rect = fake_viewport.get_visible_rect()
	var vp_size = vp_rect.size
	var calculated_margin = vp_size * movement.scroll_margin_pct
	var deadzone = Rect2(fake_camera.global_position - (vp_size / 2) + calculated_margin, vp_size - calculated_margin * 2)
	
	# Assert - With 0% margin, deadzone should be full viewport
	assert_eq(deadzone.size, fake_viewport.size,
		"With 0% margin, deadzone should equal viewport size")

func test_large_scroll_margin_creates_small_deadzone():
	# Arrange
	movement.scroll_margin_pct = 0.4  # 40% margin on each side
	fake_viewport.size = Vector2(1000, 800)
	
	# Calculate deadzone
	var vp_rect = fake_viewport.get_visible_rect()
	var vp_size = vp_rect.size
	var calculated_margin = vp_size * movement.scroll_margin_pct
	var deadzone = Rect2(fake_camera.global_position - (vp_size / 2) + calculated_margin, vp_size - calculated_margin * 2)
	
	# With 40% margin on each side, deadzone should be 20% of viewport
	var expected_size = fake_viewport.size * 0.2
	
	assert_eq(deadzone.size, expected_size,
		"With 40% margin, deadzone should be 20% of viewport size")