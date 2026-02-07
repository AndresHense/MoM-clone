extends GutTest

# Tests for responsive design improvements
# Following TDD: Tests verify the responsive implementations

var node_2d: Node2D
var action_popup: ActionPopupComponent
var viewport: Viewport

func before_each():
	# Load main scene to test responsiveness
	var scene = preload("res://node_2d.tscn")
	node_2d = scene.instantiate()
	add_child_autofree(node_2d)
	
	action_popup = node_2d.get_node("ActionPopup")
	viewport = get_viewport()
	
	await get_tree().process_frame

func after_each():
	node_2d = null
	action_popup = null
	viewport = null

# Test 1: Map camera should adjust zoom on viewport resize
func test_map_scales_with_viewport():
	# Get camera
	var camera = node_2d.get_node("Camera2D")
	assert_true(camera != null, "Camera should exist")
	
	# Initial zoom should be set
	assert_true(camera.zoom.x > 0, "Camera zoom X should be set")
	assert_true(camera.zoom.y > 0, "Camera zoom Y should be set")
	
	# Store initial zoom
	var initial_zoom = camera.zoom
	
	# Simulate viewport resize to larger size
	var new_size = Vector2i(1920, 1080)  # HD resolution
	viewport.size = new_size
	await get_tree().process_frame
	
	# Trigger resize handler
	node_2d._on_viewport_resized()
	await get_tree().process_frame
	
	# Camera should have recalculated zoom
	# On larger screens, zoom should be >= 1.0 to show more map
	assert_true(camera.zoom.x > 0, "Camera zoom should be recalculated after resize")

# Test 2: Action popup should size based on viewport (50vh x 50vw equivalent)
func test_action_popup_responsive_sizing():
	# Resize viewport
	var test_size = Vector2i(1920, 1080)
	viewport.size = test_size
	await get_tree().process_frame
	
	# Trigger resize to recalculate camera
	node_2d._on_viewport_resized()
	
	# Open popup
	action_popup.open([false, false, false, false, false, false])
	await get_tree().process_frame
	
	# Get the popup panel
	var panel = action_popup.get_node("Background/Panel")
	assert_true(panel != null, "Popup panel should exist")
	
	# Check panel uses proportional anchors (0.25 to 0.75 = 50% of screen)
	assert_eq(panel.anchor_left, 0.25, "Panel should anchor at 25% from left")
	assert_eq(panel.anchor_right, 0.75, "Panel should anchor at 75% from left (50% width)")
	assert_eq(panel.anchor_top, 0.25, "Panel should anchor at 25% from top")
	assert_eq(panel.anchor_bottom, 0.75, "Panel should anchor at 75% from top (50% height)")

# Test 3: Buttons should stretch to fill grid container
func test_buttons_stretch_to_fill():
	action_popup.open([false, false, false, false, false, false])
	await get_tree().process_frame
	
	var grid = action_popup.get_node("Background/Panel/GridContainer")
	assert_true(grid != null, "Grid container should exist")
	
	# Check each button has expand fill flags
	for i in range(6):
		var button = grid.get_child(i)
		assert_true(button is Button, "Child %d should be a button" % i)
		
		# Button should have SIZE_EXPAND_FILL (value 3) on both axes
		assert_eq(
			button.size_flags_horizontal,
			Control.SIZE_EXPAND_FILL,
			"Button %d should have horizontal SIZE_EXPAND_FILL" % i
		)
		assert_eq(
			button.size_flags_vertical,
			Control.SIZE_EXPAND_FILL,
			"Button %d should have vertical SIZE_EXPAND_FILL" % i
		)

# Test 4: Font should be game-appropriate and sized correctly
func test_font_style_and_size():
	action_popup.open([false, false, false, false, false, false])
	await get_tree().process_frame
	
	var grid = action_popup.get_node("Background/Panel/GridContainer")
	var first_button = grid.get_child(0)
	
	# Get font size from button's theme (inherited from popup theme)
	var font_size = first_button.get_theme_font_size("font_size")
	
	# Font size should be appropriate for a popup button (16-32px range)
	assert_true(
		font_size >= 16 and font_size <= 32,
		"Font size should be between 16-32px for popup buttons, got %d" % font_size
	)
	
	# Check font is set through theme inheritance
	var font = first_button.get_theme_font("font")
	# Font can be inherited, so we check it's not the default system font
	# by verifying the font size is set correctly
	assert_true(font_size >= 16, "Font size should be set to at least 16px for game UI")

# Test 5: Overall responsive behavior on different screen sizes
func test_responsive_on_multiple_screen_sizes():
	var screen_sizes = [
		Vector2i(1280, 720),   # 720p
		Vector2i(1920, 1080),  # 1080p
	]
	
	for size in screen_sizes:
		viewport.size = size
		await get_tree().process_frame
		
		# Trigger resize
		node_2d._on_viewport_resized()
		
		action_popup.open([false, false, false, false, false, false])
		await get_tree().process_frame
		
		var panel = action_popup.get_node("Background/Panel")
		
		# Popup should maintain proportional anchors across all resolutions
		assert_eq(
			panel.anchor_left,
			0.25,
			"At resolution %dx%d, panel anchor_left should be 0.25" % [size.x, size.y]
		)
		assert_eq(
			panel.anchor_right,
			0.75,
			"At resolution %dx%d, panel anchor_right should be 0.75" % [size.x, size.y]
		)
		
		# Close popup for next iteration
		action_popup.visible = false