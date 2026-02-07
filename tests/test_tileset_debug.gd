extends GutTest

# Specialized debugging tests for TileSet atlas source errors
# Based on error analysis from Godot logs

# Test data extracted from error logs
const PROBLEMATIC_COORDINATES = [
	Vector2i(17, 25), Vector2i(34, 25), Vector2i(35, 25),
	Vector2i(16, 26), Vector2i(17, 26), Vector2i(18, 26),
	Vector2i(24, 26), Vector2i(25, 26), Vector2i(27, 26),
	Vector2i(31, 26), Vector2i(32, 26), Vector2i(33, 26),
	Vector2i(34, 26), Vector2i(35, 26), Vector2i(36, 26),
	Vector2i(37, 26), Vector2i(15, 27), Vector2i(16, 27),
	Vector2i(17, 27), Vector2i(18, 27), Vector2i(19, 27),
	Vector2i(24, 27), Vector2i(25, 27), Vector2i(26, 27),
	Vector2i(27, 27), Vector2i(28, 27), Vector2i(31, 27),
	Vector2i(32, 27), Vector2i(33, 27), Vector2i(34, 27),
	Vector2i(35, 27), Vector2i(36, 27), Vector2i(37, 27),
	Vector2i(38, 27), Vector2i(40, 27), Vector2i(41, 27),
	Vector2i(42, 27), Vector2i(43, 27), Vector2i(44, 27),
	Vector2i(45, 27), Vector2i(6, 28), Vector2i(7, 28),
	Vector2i(8, 28), Vector2i(9, 28), Vector2i(10, 28),
	Vector2i(15, 28), Vector2i(16, 28), Vector2i(17, 28),
	Vector2i(18, 28), Vector2i(23, 28), Vector2i(24, 28),
	Vector2i(25, 28), Vector2i(26, 28), Vector2i(27, 28),
	Vector2i(28, 28), Vector2i(31, 28), Vector2i(32, 28),
	Vector2i(33, 28), Vector2i(34, 28), Vector2i(35, 28),
	Vector2i(36, 28), Vector2i(37, 28), Vector2i(38, 28),
	Vector2i(39, 28), Vector2i(40, 28), Vector2i(41, 28),
	Vector2i(42, 28), Vector2i(43, 28), Vector2i(44, 28),
	Vector2i(45, 28), Vector2i(46, 28), Vector2i(51, 28),
	Vector2i(52, 28), Vector2i(59, 28), Vector2i(60, 28)
]

# TileSet configuration from scene analysis
const TILESET_TEXTURE_SIZE = Vector2i(138, 199)  # From texture_region_size
const TILESET_MARGINS = Vector2i(71, 0)         # From margins
const TILESET_TILE_SIZE = Vector2i(126, 73)    # From tile_size in TileSet

var tileset_atlas_source: TileSetAtlasSource
var tileset: TileSet

func before_each():
	# Create test TileSet with same configuration as scene
	tileset_atlas_source = TileSetAtlasSource.new()
	tileset_atlas_source.texture_region_size = TILESET_TEXTURE_SIZE
	tileset_atlas_source.margins = TILESET_MARGINS
	
	tileset = TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_HEXAGON
	tileset.tile_layout = 1  # POINTY_TOP layout constant
	tileset.tile_size = TILESET_TILE_SIZE
	tileset.uv_clipping = true
	tileset.add_source(tileset_atlas_source, 0)

func after_each():
	# Cleanup
	if tileset:
		tileset.clear()
	tileset = null
	tileset_atlas_source = null

# Test 1: Verify texture boundaries and coordinate validation
func test_tileset_atlas_source_texture_boundaries():
	var max_x = (TILESET_TEXTURE_SIZE.x - TILESET_MARGINS.x) / TILESET_TILE_SIZE.x
	var max_y = (TILESET_TEXTURE_SIZE.y - TILESET_MARGINS.y) / TILESET_TILE_SIZE.y
	
	# Calculate valid coordinate ranges
	var valid_x_range = range(TILESET_MARGINS.x / TILESET_TILE_SIZE.x, max_x)
	var valid_y_range = range(TILESET_MARGINS.y / TILESET_TILE_SIZE.y, max_y)
	
	gut.p("Valid X range: " + str(valid_x_range))
	gut.p("Valid Y range: " + str(valid_y_range))
	
	# Verify problematic coordinates are outside valid range
	for coord in PROBLEMATIC_COORDINATES:
		var is_valid_x = coord.x in valid_x_range
		var is_valid_y = coord.y in valid_y_range
		var is_valid = is_valid_x and is_valid_y
		
		if not is_valid:
			gut.p("Invalid coordinate detected: " + str(coord))
		
		# Most problematic coordinates should be invalid
		if coord.x > 10 or coord.y > 5:
			assert_false(is_valid, "Coordinate " + str(coord) + " should be invalid")

# Test 2: Reproduce specific TileSet creation errors
func test_reproduce_tileset_creation_errors():
	# Try to create tiles at problematic coordinates
	# This should trigger the same errors seen in logs
	for coord in PROBLEMATIC_COORDINATES.slice(0, 10):  # Test first 10 to avoid spam
		# Expect engine errors when trying to create tiles at invalid coordinates
		assert_engine_error("create_tile", "Should fail when creating tile at " + str(coord))
		
		# Attempt to create tile (this should fail)
		tileset_atlas_source.create_tile(coord)
		
		# Verify tile was not actually created
		assert_false(tileset_atlas_source.has_tile(coord), "Tile should not exist at invalid coord " + str(coord))

# Test 3: Test valid coordinates work correctly
func test_tileset_valid_coordinates_work():
	# Test coordinates that should be valid
	var valid_coords = [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)]
	
	for coord in valid_coords:
		# Should not create errors for valid coordinates
		tileset_atlas_source.create_tile(coord)
		assert_true(tileset_atlas_source.has_tile(coord), "Valid tile should exist at " + str(coord))

# Test 4: Test alternative tile creation errors
func test_tileset_alternative_tile_errors():
	# First create a valid base tile
	var base_coord = Vector2i(2, 2)
	tileset_atlas_source.create_tile(base_coord)
	
	# Try to create alternative tiles at problematic coordinates
	for coord in PROBLEMATIC_COORDINATES.slice(0, 5):
		# Should fail when trying to create alternative tiles at invalid coordinates
		assert_engine_error("create_alternative_tile", "Should fail when creating alt tile at " + str(coord))
		
		# This should fail
		tileset_atlas_source.create_alternative_tile(base_coord, coord)

# Test 5: Test has_alternative_tile errors
func test_tileset_has_alternative_tile_errors():
	# Try to check for alternative tiles at invalid coordinates
	for coord in PROBLEMATIC_COORDINATES.slice(0, 5):
		# Should return false (no error) but log shows errors when called
		var has_alt = tileset_atlas_source.has_alternative_tile(coord, 0)
		assert_false(has_alt, "Should not have alternative tile at invalid coord " + str(coord))

# Test 6: Validate castle coordinates specifically
func test_castle_coordinates_validation():
	# From node_2d.gd: castle_atlas_coords = Vector2i(3, 2)
	var castle_coord = Vector2i(3, 2)
	
	# Castle coordinate should be valid
	tileset_atlas_source.create_tile(castle_coord)
	assert_true(tileset_atlas_source.has_tile(castle_coord), "Castle tile should be creatable")
	
	# Test castle tile with custom data
	var tile_data = tileset_atlas_source.get_tile_data(castle_coord, 0)
	tile_data.set_custom_data("is_castle", true)
	
	assert_eq(tile_data.get_custom_data("is_castle"), true, "Castle custom data should be settable")

# Test 7: Test MovementComponent with invalid coordinates
func test_movement_component_invalid_coordinates():
	var movement_comp = MovementComponent.new()
	var fake_tilemap = FakeTilemap.new(true, Vector2i.ZERO, null)
	movement_comp.tilemap = fake_tilemap
	
	# Test with problematic coordinates
	for coord in PROBLEMATIC_COORDINATES.slice(0, 5):
		movement_comp.player_coord = coord
		
		# Should handle invalid coordinates gracefully
		movement_comp.try_move(TileSet.CELL_NEIGHBOR_LEFT_SIDE)
		# Should not crash or create errors

# Test 8: Test BorderComponent with invalid coordinates
func test_border_component_invalid_coordinates():
	var border_comp = BorderComponent.new()
	var fake_tilemap = FakeTilemap.new(true, Vector2i.ZERO, null)
	
	# Test with problematic coordinates
	for coord in PROBLEMATIC_COORDINATES.slice(0, 3):
		# Should handle invalid coordinates gracefully
		border_comp.update_border(coord, fake_tilemap)
		# Should not crash or create errors

# Test 9: Test error tracking and reporting
func test_error_tracking_and_reporting():
	# Clear any previous errors
	get_errors().clear()
	
	# Trigger some known errors
	for coord in PROBLEMATIC_COORDINATES.slice(0, 3):
		tileset_atlas_source.create_tile(coord)
	
	# Check that errors were tracked
	var errors = get_errors()
	assert_gt(errors.size(), 0, "Should have tracked TileSet creation errors")
	
	# Verify error details
	for error in errors:
		gut.p("Tracked error: " + str(error))
		assert_true(error.text.contains("create_tile") or error.text.contains("TileSetAtlasSource"), 
			"Error should be TileSet-related")

# Test 10: Test safe coordinate access patterns
func test_safe_coordinate_access_patterns():
	var safe_coords = []
	var unsafe_coords = []
	
	# Determine which coordinates are safe
	for coord in PROBLEMATIC_COORDINATES:
		var max_x = (TILESET_TEXTURE_SIZE.x - TILESET_MARGINS.x) / TILESET_TILE_SIZE.x
		var max_y = (TILESET_TEXTURE_SIZE.y - TILESET_MARGINS.y) / TILESET_TILE_SIZE.y
		
		if coord.x < max_x and coord.y < max_y:
			safe_coords.append(coord)
		else:
			unsafe_coords.append(coord)
	
	gut.p("Safe coordinates: " + str(safe_coords.size()))
	gut.p("Unsafe coordinates: " + str(unsafe_coords.size()))
	
	# Test that safe coordinates work
	for coord in safe_coords.slice(0, 3):
		tileset_atlas_source.create_tile(coord)
		assert_true(tileset_atlas_source.has_tile(coord), "Safe coordinate should work: " + str(coord))
	
	# Test that unsafe coordinates fail (but don't crash)
	for coord in unsafe_coords.slice(0, 3):
		assert_engine_error("create_tile", "Unsafe coordinate should fail gracefully: " + str(coord))
		tileset_atlas_source.create_tile(coord)

# Helper class for testing invalid tilemap scenarios
class FakeTilemap:
	var _empty: bool
	var _atlas_coords: Vector2i
	var _custom_data
	
	func _init(empty: bool = false, atlas: Vector2i = Vector2i.ZERO, data = null):
		_empty = empty
		_atlas_coords = atlas
		_custom_data = data
	
	func get_cell_source_id(coord: Vector2i) -> int:
		return -1 if _empty else 0
	
	func get_cell_atlas_coords(coord: Vector2i) -> Vector2i:
		return _atlas_coords
	
	func get_cell_custom_data(layer: int, coord: Vector2i):
		return _custom_data