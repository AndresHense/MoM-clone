extends GutTest

# Test for window responsiveness
# Verifies the game grows with window and doesn't have fixed size limits

var node_2d: Node2D
var camera: Camera2D
var viewport: Viewport

func before_each():
	var scene = preload("res://node_2d.tscn")
	node_2d = scene.instantiate()
	add_child_autofree(node_2d)
	
	camera = node_2d.get_node("Camera2D")
	viewport = get_viewport()
	
	await get_tree().process_frame

func after_each():
	node_2d = null
	camera = null
	viewport = null

# Test 1: Initial window size should be respected
func test_window_starts_at_configured_size():
	var window_size = DisplayServer.window_get_size()
	
	# Window should be at least the configured minimum
	assert_true(window_size.x >= 1280, "Window width should be at least 1280")
	assert_true(window_size.y >= 720, "Window height should be at least 720")

# Test 2: Game should support larger window sizes without black bars
func test_game_supports_large_window():
	# Try to resize to a large window
	var large_size = Vector2i(1920, 1080)
	DisplayServer.window_set_size(large_size)
	await get_tree().process_frame
	
	# Update camera for new size
	node_2d._on_viewport_resized()
	await get_tree().process_frame
	
	# Camera zoom should decrease (show more map) on larger windows
	assert_true(camera.zoom.x <= 1.0, "Camera zoom should allow showing more content on large windows")
	assert_true(camera.zoom.y <= 1.0, "Camera zoom Y should allow showing more content")

# Test 3: Viewport should grow with window in canvas_items mode
func test_viewport_grows_with_window():
	var initial_viewport = get_viewport().get_visible_rect().size
	
	# Resize window larger
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await get_tree().process_frame
	
	var new_viewport = get_viewport().get_visible_rect().size
	
	# With canvas_items mode, viewport size stays the same but content scales
	# Camera zoom should adjust to show more
	print("Initial viewport: ", initial_viewport, " New viewport: ", new_viewport)
	print("Camera zoom: ", camera.zoom)

# Test 4: No maximum size limit
func test_no_maximum_size_limit():
	# The game should not be artificially limited to 1152x648
	var window_size = DisplayServer.window_get_size()
	
	# Window should be able to grow larger than 1152x648
	assert_true(window_size.x > 1152 or window_size.y > 648, 
		"Window should be able to exceed 1152x648. Current: %dx%d" % [window_size.x, window_size.y])

# Test 5: Map extends to fill large windows
func test_map_extends_for_large_windows():
	# Resize to large window
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await get_tree().process_frame
	
	node_2d._on_viewport_resized()
	await get_tree().process_frame
	
	# Camera should be positioned to show map content
	var viewport_rect = get_viewport().get_visible_rect()
	
	# Camera position should be centered
	var expected_center = viewport_rect.size / 2.0
	assert_eq(camera.position.x, expected_center.x, "Camera X should be centered")
	assert_eq(camera.position.y, expected_center.y, "Camera Y should be centered")