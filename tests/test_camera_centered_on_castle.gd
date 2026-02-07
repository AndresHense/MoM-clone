extends GutTest

# Test to verify camera is centered on the castle tile at game start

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

# Test: Camera should be exactly at the castle position
func test_camera_centered_on_castle():
	# Get player position (should be at castle)
	var player_coord = movement_comp.player_coord
	var expected_world_pos = tilemap.map_to_local(player_coord)
	
	# Camera should be exactly at the player's world position
	assert_eq(camera.position.x, expected_world_pos.x, 
		"Camera X should be at castle world position. Expected: %.1f, Got: %.1f" % [expected_world_pos.x, camera.position.x])
	assert_eq(camera.position.y, expected_world_pos.y, 
		"Camera Y should be at castle world position. Expected: %.1f, Got: %.1f" % [expected_world_pos.y, camera.position.y])

# Test: Player should be on a castle tile
func test_player_on_castle_tile():
	var player_coord = movement_comp.player_coord
	var atlas_coords = tilemap.get_cell_atlas_coords(player_coord)
	var castle_atlas = Vector2i(3, 2)
	
	assert_eq(atlas_coords, castle_atlas, 
		"Player should be on castle tile. Coord: %s, Atlas: %s" % [str(player_coord), str(atlas_coords)])

# Test: Camera stays fixed when player moves within center area
func test_camera_stays_fixed_in_center():
	# Get initial position
	var initial_pos = camera.position
	var initial_coord = movement_comp.player_coord
	
	# Simulate player movement within center (not near edge)
	var new_coord = Vector2i(initial_coord.x + 1, initial_coord.y)
	movement_comp.player_coord = new_coord
	node_2d._on_position_changed(new_coord)
	
	# Camera should stay fixed (player is not near edge)
	assert_eq(camera.position.x, initial_pos.x, "Camera X should stay fixed when player in center")
	assert_eq(camera.position.y, initial_pos.y, "Camera Y should stay fixed when player in center")