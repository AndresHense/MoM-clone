extends GutTest

# Test for action_popup startup state bug
# The popup should not be visible at game start and should only open when 'J' is pressed

var action_popup: ActionPopupComponent

func before_each():
	# Load the popup scene and instantiate it
	var scene = load("res://scenes/action_popup.tscn")
	action_popup = scene.instantiate()
	add_child_autofree(action_popup)
	# Wait one frame to ensure _ready() has been called
	await get_tree().process_frame

# Test 1: Action popup should NOT be visible when instantiated
func test_action_popup_starts_hidden():
	# The popup should be hidden when instantiated
	assert_false(action_popup.visible, "Action popup should not be visible at startup")

# Test 2: Action popup should become visible when open() is called
func test_action_popup_opens_when_open_called():
	# Initially should be hidden
	assert_false(action_popup.visible, "Popup should start hidden")
	
	# Call open with all buttons enabled
	action_popup.open([false, false, false, false, false, false])
	
	# Now should be visible
	assert_true(action_popup.visible, "Action popup should be visible after calling open()")

# Test 3: Action popup should close when visible is set to false
func test_action_popup_closes_when_visible_set_false():
	# Open popup first
	action_popup.open([false, false, false, false, false, false])
	assert_true(action_popup.visible, "Popup should be visible")
	
	# Close it
	action_popup.visible = false
	
	# Should be hidden
	assert_false(action_popup.visible, "Popup should be hidden after setting visible = false")

# Test 4: Test that action_popup component has correct initial state
func test_action_popup_component_initial_state():
	# Check that the popup component has the expected initial state
	assert_false(action_popup.visible, "visible should be false")
	assert_eq(action_popup.current_focus_index, 0, "current_focus_index should start at 0")
	assert_eq(action_popup.disabled_buttons.size(), 6, "disabled_buttons should have 6 entries")
	
	# All buttons should be enabled by default (before calling open)
	for i in range(6):
		assert_false(action_popup.disabled_buttons[i], "Button %d should not be disabled initially" % i)
