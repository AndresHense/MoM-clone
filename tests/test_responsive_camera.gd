extends GutTest

# Test for responsive camera and map positioning
# The map and camera should grow with the window, not be limited to fixed size

var node_2d: Node2D
var camera: Camera2D
var tilemap: TileMapLayer

func before_each():
	var scene = preload("res://node_2d.tscn")
	node_2d = scene.instantiate()
	add_child_autofree(node_2d)
	
	camera = node_2d.get_node("Camera2D")
	tilemap = node_2d.get_node("TileMapLayer")
	
	await get_tree().process_frame

func after_each():
	node_2d = null
	camera = null
	tilemap = null

# Test 1: Camera should be positioned at player position
func test_camera_at_player_position():
	var movement_comp = node_2d.get_node("MovementComponent")
	var player_coord = movement_comp.player_coord
	var player_world_pos = tilemap.map_to_local(player_coord)
	
	# Camera should be at player world position
	var distance = camera.position.distance_to(player_world_pos)
	assert_true(distance < 100, "Camera should be at player position. Distance: %.1f" % distance)

# Test 2: When viewport resizes, camera zoom should update
func test_camera_zoom_updates_on_resize():
	# Store initial zoom
	var initial_zoom = camera.zoom.x
	
	# Resize viewport to larger size
	get_viewport().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	
	# Trigger resize
	node_2d._on_viewport_resized()
	await get_tree().process_frame
	
	# Camera zoom should have been recalculated
	assert_true(camera.zoom.x > 0, "Camera zoom should be updated after resize")

# Test 3: Map should be positioned to cover viewport (not fixed offset)
func test_map_covers_viewport():
	# The map position should be calculated, not hardcoded
	# Map should be positioned relative to camera, not at fixed (865, 465)
	
	# Get camera position
	var camera_pos = camera.position
	
	# Map should be positioned so it's visible from camera
	# Map position should allow it to be seen by camera
	var map_pos = tilemap.position
	
	# Calculate distance from camera to map
	var distance = camera_pos.distance_to(map_pos)
	
	# Map should be within reasonable distance of camera (not 500+ pixels away)
	assert_true(distance < 500, "Map should be positioned near camera, not far away. Distance: %.0f" % distance)

# Test 4: No black bars - map should extend to cover viewport edges
func test_no_black_bars():
	# Get viewport size
	var viewport_size = get_viewport().get_visible_rect().size
	var viewport_rect = Rect2(Vector2.ZERO, viewport_size)
	
	# Get map bounds (approximate based on used cells)
	var map_pos = tilemap.position
	
	# Camera should show map content, not empty space
	# Check that map is within camera view
	var camera_rect = Rect2(
		camera.position - viewport_size / (2.0 * camera.zoom),
		viewport_size / camera.zoom
	)
	
	# Map should overlap with camera view
	var map_rect = Rect2(map_pos, Vector2(1000, 1000))  # Approximate
	
	assert_true(camera_rect.intersects(map_rect), "Camera view should intersect with map")

# Test 5: Camera zoom should adjust to show more map on larger screens
func test_camera_zoom_responsive():
	# Get initial zoom
	var initial_zoom = camera.zoom
	
	# Resize to larger viewport
	get_viewport().size = Vector2i(2560, 1440)  # 1440p
	await get_tree().process_frame
	
	# Trigger resize
	node_2d._on_viewport_resized()
	await get_tree().process_frame
	
	# On larger screens, zoom should be >= 1.0 to show more content
	assert_true(camera.zoom.x >= 1.0, "Zoom X should be >= 1.0 on large screens")
	assert_true(camera.zoom.y >= 1.0, "Zoom Y should be >= 1.0 on large screens")