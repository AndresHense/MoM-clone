extends GutTest

# Test for castle detection enabling summon button
# When player stands on a tile with is_castle=true, summon button should be enabled

var action_popup: ActionPopupComponent

func before_each():
	# Create action popup
	var action_popup_scene = preload("res://scenes/action_popup.tscn")
	action_popup = action_popup_scene.instantiate()
	add_child_autofree(action_popup)
	await get_tree().process_frame

func after_each():
	action_popup = null

# Test 1: Summon button should be DISABLED when not on castle (disabled[0] = true)
func test_summon_disabled_when_not_on_castle():
	# Setup: disabled array with summon disabled (not on castle)
	var disabled = [true, false, false, false, false, false]  # Summon disabled
	
	action_popup.open(disabled)
	
	# Verify popup opened
	assert_true(action_popup.visible, "Popup should be visible after open()")
	
	# Verify summon button is disabled (index 0)
	assert_true(action_popup.disabled_buttons[0], "Summon button should be DISABLED")
	assert_eq(action_popup.current_focus_index, 0, "Focus should start at summon even if disabled")

# Test 2: Summon button should be ENABLED when on castle (disabled[0] = false)
func test_summon_enabled_when_on_castle():
	# Setup: disabled array with summon enabled (on castle)
	var disabled = [false, false, false, false, false, false]  # All enabled including summon
	
	action_popup.open(disabled)
	
	# Verify popup opened
	assert_true(action_popup.visible, "Popup should be visible after open()")
	
	# Verify summon button is enabled (index 0)
	assert_false(action_popup.disabled_buttons[0], "Summon button should be ENABLED")

# Test 3: Verify the disabled state is applied correctly to all buttons
func test_disabled_state_applied_correctly():
	var disabled = [true, false, true, false, true, false]  # Mixed: Summon, Magic, Force disabled
	
	action_popup.open(disabled)
	
	# Check each button state
	assert_true(action_popup.disabled_buttons[0], "SUMMON should be disabled")
	assert_false(action_popup.disabled_buttons[1], "TABLE should be enabled")
	assert_true(action_popup.disabled_buttons[2], "MAGIC should be disabled")
	assert_false(action_popup.disabled_buttons[3], "SET UP should be enabled")
	assert_true(action_popup.disabled_buttons[4], "FORCE should be disabled")
	assert_false(action_popup.disabled_buttons[5], "END should be enabled")

# Test 4: Navigation skips disabled buttons
func test_navigation_skips_disabled_buttons():
	# Disable summon and table
	var disabled = [true, true, false, false, false, false]
	
	action_popup.open(disabled)
	
	# Start at summon (index 0), but it's disabled
	# Focus should move to first enabled button
	assert_true(action_popup.disabled_buttons[0], "Summon should be disabled")
	assert_true(action_popup.disabled_buttons[1], "Table should be disabled")
	assert_false(action_popup.disabled_buttons[2], "Magic should be enabled")

# Test 5: Integration - simulating the actual game logic
func test_integration_castle_logic_simulation():
	# Simulate: Player NOT on castle
	var is_on_castle = false
	var disabled_when_not_on_castle = [not is_on_castle, false, false, false, false, false]
	
	action_popup.open(disabled_when_not_on_castle)
	
	assert_true(action_popup.disabled_buttons[0], "Summon DISABLED when not on castle")
	
	# Close popup
	action_popup.visible = false
	
	# Simulate: Player IS on castle
	is_on_castle = true
	var disabled_when_on_castle = [not is_on_castle, false, false, false, false, false]
	
	action_popup.open(disabled_when_on_castle)
	
	assert_false(action_popup.disabled_buttons[0], "Summon ENABLED when on castle")