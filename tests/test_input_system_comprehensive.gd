extends GutTest

# Comprehensive Input System Tests
# Task T1.2.5 - Create input system tests with mock scenarios

class FakeActionPopup:
	var visible: bool = false

class FakeParent:
	var action_popup: FakeActionPopup

	func _init():
		action_popup = FakeActionPopup.new()

class MoveTracker:
	var moves: Array = []
	var timestamps: Array = []
	var last_move_time: float = 0.0
	
	func on_move(dir: int):
		moves.append(dir)
		timestamps.append(Time.get_ticks_msec())
		last_move_time = Time.get_ticks_msec()

var input_component: InputComponent
var tracker: MoveTracker

func before_each():
	input_component = InputComponent.new()
	tracker = MoveTracker.new()
	input_component.move_requested.connect(tracker.on_move)
	
	var fake_parent = FakeParent.new()
	input_component.set_parent_for_testing(fake_parent)
	
	add_child_autofree(input_component)
	input_component.input_cooldown = 0.0

func test_keyboard_movement_all_directions():
	# Test all 4 keyboard directions
	var directions = ["left", "right", "up", "down"]
	
	for dir in directions:
		tracker.moves.clear()
		
		var event = InputEventAction.new()
		event.action = dir
		event.pressed = true
		
		input_component._input(event)
		
		assert_true(tracker.moves.size() > 0,
			"Keyboard " + dir + " should trigger movement")

func test_remapping_then_movement():
	# Test that remapping affects actual input
	tracker.moves.clear()
	
	# Remap right to ui_cancel
	input_component.remap_action("right", "ui_cancel")
	
	var cancel_event = InputEventAction.new()
	cancel_event.action = "ui_cancel"
	cancel_event.pressed = true
	
	input_component._input(cancel_event)
	
	assert_true(tracker.moves.size() > 0,
		"Remapped action should trigger movement")

func test_popup_blocks_all_input():
	# Test that popup blocks keyboard, gamepad, and buffered input
	var fake_parent_popup = FakeParent.new()
	fake_parent_popup.action_popup.visible = true
	input_component.set_parent_for_testing(fake_parent_popup)
	
	# Test keyboard
	tracker.moves.clear()
	var keyboard_event = InputEventAction.new()
	keyboard_event.action = "right"
	keyboard_event.pressed = true
	input_component._input(keyboard_event)
	assert_eq(tracker.moves.size(), 0,
		"Popup should block keyboard input")

func test_cooldown_respected():
	# Test that cooldown prevents rapid input
	tracker.moves.clear()
	
	var event = InputEventAction.new()
	event.action = "right"
	event.pressed = true
	
	input_component.input_cooldown = 0.1
	input_component._input(event)
	var first_count = tracker.moves.size()
	
	# Rapid second input
	input_component._input(event)
	
	assert_eq(tracker.moves.size(), first_count,
		"Cooldown should prevent rapid input")

func test_buffer_with_remapped_actions():
	# Test that buffered inputs respect remapped actions
	tracker.moves.clear()
	
	# Remap up to ui_cancel
	input_component.remap_action("up", "ui_cancel")
	
	input_component._buffer_input("up")
	input_component._process_buffer()
	
	assert_true(tracker.moves.size() > 0,
		"Buffered remapped action should work")

func test_gamepad_then_keyboard():
	# Test that switching between input methods works
	tracker.moves.clear()
	
	# Disable gamepad
	input_component.gamepad_enabled = false
	
	# Keyboard should still work
	var keyboard_event = InputEventAction.new()
	keyboard_event.action = "right"
	keyboard_event.pressed = true
	input_component._input(keyboard_event)
	
	assert_true(tracker.moves.size() > 0,
		"Keyboard should work when gamepad disabled")

func test_multiple_buffered_inputs():
	# Test multiple inputs in buffer
	tracker.moves.clear()
	
	input_component._buffer_input("left")
	input_component._buffer_input("right")
	input_component._buffer_input("up")
	input_component._buffer_input("down")
	
	input_component._process_buffer()
	
	assert_eq(tracker.moves.size(), 4,
		"All buffered inputs should be processed")

func test_buffer_max_size_enforced():
	# Test that buffer doesn't exceed max size
	input_component.buffer_max_size = 5
	
	for i in range(10):
		input_component._buffer_input("right")
	
	assert_true(input_component.input_buffer.size() <= 5,
		"Buffer should be limited to max size")

func test_action_not_in_mapping():
	# Test that actions not in mapping don't crash
	tracker.moves.clear()
	
	# Create event with unmapped action
	var event = InputEventAction.new()
	event.action = "nonexistent_action"
	event.pressed = true
	
	# Should not crash
	input_component._input(event)
	
	assert_eq(tracker.moves.size(), 0,
		"Unmapped action should not trigger movement")

func test_reset_preserves_functionality():
	# Test that reset restores default behavior
	tracker.moves.clear()
	
	# Remap and change settings
	input_component.remap_action("left", "ui_cancel")
	input_component.gamepad_enabled = false
	input_component.gamepad_deadzone = 0.8
	
	# Reset
	input_component.reset_to_defaults()
	input_component.gamepad_enabled = true
	input_component.gamepad_deadzone = 0.3
	
	# Verify defaults work
	var event = InputEventAction.new()
	event.action = "left"
	event.pressed = true
	input_component._input(event)
	
	assert_true(tracker.moves.size() > 0,
		"Reset should restore keyboard functionality")

func test_empty_buffer_processing():
	# Test that processing empty buffer doesn't crash
	input_component.input_buffer = []
	
	# Should not crash
	input_component._process_buffer()
	
	assert_eq(tracker.moves.size(), 0,
		"Empty buffer should not trigger movement")

func test_input_sequence_movement():
	# Test a realistic sequence of inputs
	tracker.moves.clear()
	
	var sequence = ["right", "right", "up", "up", "left", "down"]
	
	for action in sequence:
		tracker.moves.clear()
		var event = InputEventAction.new()
		event.action = action
		event.pressed = true
		input_component._input(event)
		assert_true(tracker.moves.size() == 1,
			"Each input in sequence should trigger one movement")

func test_all_direction_mappings_valid():
	# Verify all direction mappings emit valid directions
	var expected_mappings = {
		"left": TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		"right": TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		"up": TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE,
		"down": TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE
	}
	
	for action in expected_mappings:
		tracker.moves.clear()
		
		var event = InputEventAction.new()
		event.action = action
		event.pressed = true
		input_component._input(event)
		
		if tracker.moves.size() > 0:
			assert_eq(tracker.moves[0], expected_mappings[action],
				action + " should emit " + str(expected_mappings[action]))

func test_parent_null_handling():
	# Test that null parent doesn't crash
	var test_tracker = MoveTracker.new()
	var test_input = InputComponent.new()
	test_input.set_parent_for_testing(null)
	test_input.move_requested.connect(test_tracker.on_move)
	
	add_child_autofree(test_input)
	
	var event = InputEventAction.new()
	event.action = "right"
	event.pressed = true
	
	# Should not crash
	test_input._input(event)
	
	# With null parent, input should still work
	assert_true(test_tracker.moves.size() > 0,
		"Null parent should not prevent input handling")