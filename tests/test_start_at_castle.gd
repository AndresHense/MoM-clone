extends GutTest

# Test for starting at castle tile
# The game should start with player on the first castle tile and camera centered there

var node_2d: Node2D
var camera: Camera2D
var tilemap: TileMapLayer
var movement_comp: Node

func before_each():
	var scene = preload("res://node_2d.tscn")
	node_2d = scene.instantiate()
	add_child_autofree(node_2d)
	
	camera = node_2d.get_node("Camera2D")
	tilemap = node_2d.get_node("TileMapLayer")
	movement_comp = node_2d.get_node("MovementComponent")
	
	await get_tree().process_frame

func after_each():
	node_2d = null
	camera = null
	tilemap = null
	movement_comp = null

# Test 1: Player should start on a castle tile
func test_player_starts_on_castle():
	# Get player position
	var player_coord = movement_comp.player_coord
	
	# Check if this is a castle tile
	var atlas_coords = tilemap.get_cell_atlas_coords(player_coord)
	var castle_atlas = Vector2i(3, 2)
	
	assert_eq(atlas_coords, castle_atlas, "Player should start on castle tile (atlas 3,2)")

# Test 2: Camera should be centered on the starting castle tile
func test_camera_centered_on_starting_castle():
	# Get castle world position
	var castle_coord = movement_comp.player_coord
	var castle_world_pos = tilemap.map_to_local(castle_coord)
	
	# Camera should be at the castle's world position (centered on the tile)
	assert_eq(camera.position.x, castle_world_pos.x, 
		"Camera X should be at castle world position. Expected: %.1f, Got: %.1f" % [castle_world_pos.x, camera.position.x])
	assert_eq(camera.position.y, castle_world_pos.y, 
		"Camera Y should be at castle world position. Expected: %.1f, Got: %.1f" % [castle_world_pos.y, camera.position.y])

# Test 3: Castle tile should exist in the map
func test_castle_tile_exists():
	# Search for castle tile (atlas coords 3,2)
	var castle_atlas = Vector2i(3, 2)
	var castle_found = false
	var castle_coord = Vector2i.ZERO
	
	# Iterate through used cells to find castle
	var used_cells = tilemap.get_used_cells()
	for cell in used_cells:
		if tilemap.get_cell_atlas_coords(cell) == castle_atlas:
			castle_found = true
			castle_coord = cell
			break
	
	assert_true(castle_found, "Castle tile should exist in the map")
	assert_true(used_cells.size() > 0, "Map should have tiles")

# Test 4: Starting position should be the first castle found
func test_starting_position_is_first_castle():
	# Find all castle tiles
	var castle_atlas = Vector2i(3, 2)
	var castle_cells = []
	
	var used_cells = tilemap.get_used_cells()
	for cell in used_cells:
		if tilemap.get_cell_atlas_coords(cell) == castle_atlas:
			castle_cells.append(cell)
	
	# Should have at least one castle
	assert_true(castle_cells.size() > 0, "Should have at least one castle tile")
	
	# Player should be on the first castle
	var first_castle = castle_cells[0]
	assert_eq(movement_comp.player_coord, first_castle, "Player should start on first castle")

# Test 5: When game starts, summon button should be enabled (on castle)
func test_summon_enabled_at_start():
	# Simulate opening popup at start
	var is_on_castle = node_2d._check_castle_tile()
	
	assert_true(is_on_castle, "Should be on castle at game start")
	
	# Open popup
	var action_popup = node_2d.get_node("ActionPopup")
	var disabled = [not is_on_castle, false, false, false, false, false]
	action_popup.open(disabled)
	
	# Summon should be enabled
	assert_false(action_popup.disabled_buttons[0], "Summon should be enabled when starting on castle")