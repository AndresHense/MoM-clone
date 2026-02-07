extends GutTest

# Tests for camera scroll behavior with border detection
# Requirements:
# - If border_component is NOT touching screen edge: camera stays fixed
# - If border_component touches screen edge: camera moves one tile to reveal next column

var node_2d: Node2D
var camera: Camera2D
var tilemap: TileMapLayer
var movement_comp: Node
var border_comp: Node

func before_each():
	var scene = preload("res://node_2d.tscn")
	node_2d = scene.instantiate()
	add_child_autofree(node_2d)
	
	camera = node_2d.get_node("Camera2D")
	tilemap = node_2d.get_node("TileMapLayer")
	movement_comp = node_2d.get_node("MovementComponent")
	border_comp = node_2d.get_node("BorderComponent")
	
	await get_tree().process_frame

func after_each():
	node_2d = null
	camera = null
	tilemap = null
	movement_comp = null
	border_comp = null

# Test 1: Camera should be at player position on start
func test_camera_at_player_position_on_start():
	var player_coord = movement_comp.player_coord
	var player_world_pos = tilemap.map_to_local(player_coord)
	
	# Camera should be at player world position
	var distance = camera.position.distance_to(player_world_pos)
	assert_true(distance < 50, 
		"Camera should be at player position. Distance: %.1f" % distance)

# Test 2: Camera stays fixed when player moves within center area
func test_camera_fixed_when_player_in_center():
	var initial_player_coord = movement_comp.player_coord
	var initial_camera_pos = camera.position
	
	# Move player slightly (still within center area, not near edge)
	var new_coord = Vector2i(initial_player_coord.x + 1, initial_player_coord.y)
	
	# Update player position in movement component
	movement_comp.player_coord = new_coord
	
	# Move player
	node_2d._on_position_changed(new_coord)
	await get_tree().process_frame
	
	# Camera should stay at same position (player is not near edge)
	assert_eq(camera.position.x, initial_camera_pos.x, 
		"Camera X should stay fixed when player moves within center")
	assert_eq(camera.position.y, initial_camera_pos.y, 
		"Camera Y should stay fixed when player moves within center")

# Test 3: Camera scroll configuration exists
func test_camera_scroll_configuration_exists():
	# Check that scroll margin is configured
	assert_true(node_2d.camera_scroll_margin > 0, 
		"Camera scroll margin should be configured")
	assert_true(node_2d.camera_scroll_margin < 500, 
		"Camera scroll margin should be reasonable (not too large)")

# Test 4: Border updates with player position
func test_border_updates_with_player():
	var initial_coord = movement_comp.player_coord
	var new_coord = Vector2i(initial_coord.x, initial_coord.y + 1)
	
	# Get initial border position
	var initial_border_pos = border_comp.position
	
	# Update player position in movement component
	movement_comp.player_coord = new_coord
	
	# Move player
	node_2d._on_position_changed(new_coord)
	await get_tree().process_frame
	
	# Border should have moved
	var new_border_pos = border_comp.position
	var distance_moved = initial_border_pos.distance_to(new_border_pos)
	assert_true(distance_moved > 10, 
		"Border should move when player moves. Distance: %.1f" % distance_moved)

# Test 5: Camera position is properly initialized
func test_camera_initialization():
	# Camera should not be at zero (should be at player)
	assert_false(camera.position == Vector2.ZERO, 
		"Camera should not be at origin, should be at player position")
	
	# Camera zoom should be set
	assert_true(camera.zoom.x > 0, "Camera zoom X should be positive")
	assert_true(camera.zoom.y > 0, "Camera zoom Y should be positive")