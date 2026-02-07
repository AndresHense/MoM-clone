extends GutTest

# Test suite for input action remapping
# Task T1.2.2 - Add input action remapping support

class FakeActionPopup:
	var visible: bool = false

class FakeParent:
	var action_popup = FakeActionPopup.new()

var input_component: InputComponent

func before_each():
	input_component = InputComponent.new()

func after_each():
	if is_instance_valid(input_component):
		input_component.queue_free()

func test_input_remapping_exists():
	# Verify InputComponent has remapping support
	var input = InputComponent.new()
	
	# Check for mapping dictionary
	assert_true(input.get("action_mappings") != null,
		"InputComponent should have action_mappings dictionary")

func test_default_mappings_are_set():
	# Verify default key mappings are established
	var input = InputComponent.new()
	
	# Default actions should be mapped
	assert_true(input.action_mappings.has("left"),
		"Default mappings should include 'left'")
	assert_true(input.action_mappings.has("right"),
		"Default mappings should include 'right'")
	assert_true(input.action_mappings.has("up"),
		"Default mappings should include 'up'")
	assert_true(input.action_mappings.has("down"),
		"Default mappings should include 'down'")

func test_remap_action_changes_binding():
	# Verify we can remap an action to a different key
	var input = InputComponent.new()
	
	# Get initial mapping for 'left'
	var initial_left = input.action_mappings.get("left")
	
	# Remap 'left' to 'ui_cancel'
	input.remap_action("left", "ui_cancel")
	
	# Verify mapping changed
	var new_left = input.action_mappings.get("left")
	assert_ne(initial_left, new_left,
		"Remapping should change the action binding")

func test_multiple_remaps_work():
	# Test remapping multiple actions
	var input = InputComponent.new()
	
	# Remap several actions
	input.remap_action("left", "ui_cancel")
	input.remap_action("right", "ui_accept")
	input.remap_action("up", "ui_home")
	
	# Verify all remappings took effect
	assert_eq(input.action_mappings.get("left"), "ui_cancel")
	assert_eq(input.action_mappings.get("right"), "ui_accept")
	assert_eq(input.action_mappings.get("up"), "ui_home")

func test_reset_to_defaults():
	# Test resetting to default mappings
	var input = InputComponent.new()
	
	# Store defaults
	var defaults = input.action_mappings.duplicate()
	
	# Change mappings
	input.remap_action("left", "ui_cancel")
	input.remap_action("right", "ui_accept")
	
	# Reset
	input.reset_to_defaults()
	
	# Verify restored
	assert_eq(input.action_mappings.get("left"), defaults.get("left"),
		"Left should be reset to default")
	assert_eq(input.action_mappings.get("right"), defaults.get("right"),
		"Right should be reset to default")

func test_invalid_action_handled_gracefully():
	# Test that remapping invalid action doesn't crash
	var input = InputComponent.new()
	
	# Should not crash
	input.remap_action("nonexistent_action", "some_key")
	
	# Existing mappings should be unchanged
	assert_true(input.action_mappings.has("left"))

func test_get_mapped_action():
	# Test retrieving the current key bound to an action
	var input = InputComponent.new()
	
	# Default mapping should exist
	var left_key = input.get_mapped_action("left")
	assert_ne(left_key, "", "Should return a key name for 'left'")

func test_remapping_affects_input_handling():
	# Verify remapping actually affects _input behavior
	var input = InputComponent.new()
	
	# Setup to capture move requests
	var move_requests = []
	input.move_requested.connect(func(dir): move_requests.append(dir))
	
	# Remap right to ui_cancel
	input.remap_action("right", "ui_cancel")
	
	# Create fake parent
	var fake_parent = FakeParent.new()
	input.set_parent_for_testing(fake_parent)
	
	add_child_autofree(input)
	
	# Pressing ui_cancel should now trigger right movement
	var cancel_event = InputEventAction.new()
	cancel_event.action = "ui_cancel"
	cancel_event.pressed = true
	input._input(cancel_event)
	
	# Should have received a move request
	assert_true(move_requests.size() > 0,
		"Remapped action should trigger movement")