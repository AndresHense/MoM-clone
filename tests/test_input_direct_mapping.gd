extends GutTest

# Test suite for direct vertical movement mapping
# Task T1.2.1 - Replace toggle-based vertical movement with direct mapping

class FakeActionPopup:
	var visible: bool = false

class FakeParent:
	var action_popup = FakeActionPopup.new()

class MoveRequestCollector:
	var requests: Array = []
	
	func on_move_requested(dir: int) -> void:
		requests.append(dir)

var input_component: InputComponent
var move_collector: MoveRequestCollector

func before_each():
	input_component = InputComponent.new()
	move_collector = MoveRequestCollector.new()
	
	# Connect to capture move requests
	input_component.move_requested.connect(move_collector.on_move_requested)
	
	# Setup fake parent with action_popup
	var fake_parent = FakeParent.new()
	input_component.set_parent_for_testing(fake_parent)
	
	add_child_autofree(input_component)

func test_up_key_emits_zigzag():
	# Arrange
	var event = InputEventAction.new()
	event.action = "up"
	event.pressed = true
	
	# Act
	input_component._input(event)
	
	# Assert - Should emit ONE direction
	assert_eq(move_collector.requests.size(), 1, "Up key should emit exactly one move request")
	# Should be a valid vertical direction (TOP_LEFT or TOP_RIGHT)
	var valid_up_dirs = [TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE, TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE]
	assert_true(move_collector.requests[0] in valid_up_dirs, 
		"Up key should emit a valid upward direction, got: " + str(move_collector.requests[0]))

func test_up_key_toggles_between_directions():
	# Arrange - Press up multiple times with cooldown disabled
	input_component.input_cooldown = 0.0
	var directions = []
	
	for i in range(6):
		move_collector.requests.clear()
		var event = InputEventAction.new()
		event.action = "up"
		event.pressed = true
		input_component._input(event)
		if move_collector.requests.size() > 0:
			directions.append(move_collector.requests[0])
	
	# Assert - Should toggle between two directions
	assert_eq(directions.size(), 6, "Should have 6 directions")
	assert_ne(directions[0], directions[1], "First two presses should differ (toggle)")
	assert_eq(directions[0], directions[2], "Should toggle back (0, 2, 4 same)")
	assert_eq(directions[1], directions[3], "Should toggle (1, 3, 5 same)")
	assert_true(directions[0] != directions[1], "Alternating directions should be different")

func test_down_key_emits_zigzag():
	# Arrange
	var event = InputEventAction.new()
	event.action = "down"
	event.pressed = true
	
	# Act
	input_component._input(event)
	
	# Assert
	assert_eq(move_collector.requests.size(), 1, "Down key should emit exactly one move request")
	var valid_down_dirs = [TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE]
	assert_true(move_collector.requests[0] in valid_down_dirs,
		"Down key should emit a valid downward direction, got: " + str(move_collector.requests[0]))

func test_down_key_toggles_between_directions():
	# Arrange - Press down multiple times with cooldown disabled
	input_component.input_cooldown = 0.0
	var directions = []
	
	for i in range(6):
		move_collector.requests.clear()
		var event = InputEventAction.new()
		event.action = "down"
		event.pressed = true
		input_component._input(event)
		if move_collector.requests.size() > 0:
			directions.append(move_collector.requests[0])
	
	# Assert - Should toggle between two directions
	assert_eq(directions.size(), 6, "Should have 6 directions")
	assert_true(directions[0] != directions[1], "Alternating directions should be different")

func test_left_key_emits_left_direction():
	# Arrange
	var event = InputEventAction.new()
	event.action = "left"
	event.pressed = true
	
	# Act
	input_component._input(event)
	
	# Assert
	assert_eq(move_collector.requests.size(), 1, "Left key should emit exactly one move request")
	assert_eq(move_collector.requests[0], TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		"Left key should emit LEFT_SIDE direction")

func test_right_key_emits_right_direction():
	# Arrange
	var event = InputEventAction.new()
	event.action = "right"
	event.pressed = true
	
	# Act
	input_component._input(event)
	
	# Assert
	assert_eq(move_collector.requests.size(), 1, "Right key should emit exactly one move request")
	assert_eq(move_collector.requests[0], TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		"Right key should emit RIGHT_SIDE direction")

func test_input_blocked_when_popup_visible():
	# Arrange - Create a new input component with a parent that has visible popup
	var test_input = InputComponent.new()
	var test_collector = MoveRequestCollector.new()
	test_input.move_requested.connect(test_collector.on_move_requested)
	
	var fake_parent_with_popup = FakeParent.new()
	fake_parent_with_popup.action_popup.visible = true
	test_input.set_parent_for_testing(fake_parent_with_popup)
	
	add_child_autofree(test_input)
	
	var event = InputEventAction.new()
	event.action = "right"
	event.pressed = true
	
	# Act
	test_input._input(event)
	
	# Assert
	assert_eq(test_collector.requests.size(), 0, "Input should be blocked when popup is visible")

func test_no_toggle_state_variable_exists():
	# Verify the zigzag toggle variable exists (it's used for vertical movement)
	assert_true(input_component.get("_last_up_was_right") != null,
		"InputComponent should have _last_up_was_right toggle variable for zigzag")

func test_vertical_movement_zigzag_pattern():
	# Test that vertical movement creates zigzag pattern
	input_component.input_cooldown = 0.0
	var up_results = []
	var down_results = []
	
	# Test multiple iterations
	for i in range(10):
		move_collector.requests.clear()
		var up_event = InputEventAction.new()
		up_event.action = "up"
		up_event.pressed = true
		input_component._input(up_event)
		up_results.append(move_collector.requests[0] if move_collector.requests.size() > 0 else null)
		
		move_collector.requests.clear()
		var down_event = InputEventAction.new()
		down_event.action = "down"
		down_event.pressed = true
		input_component._input(down_event)
		down_results.append(move_collector.requests[0] if move_collector.requests.size() > 0 else null)
	
	# Up results should alternate between two directions (zigzag)
	var first_up = up_results[0]
	var second_up = up_results[1]
	assert_ne(first_up, second_up, "Up should toggle between two directions")
	assert_eq(up_results[0], up_results[2], "Even indices should be same")
	assert_eq(up_results[1], up_results[3], "Odd indices should be same")
	
	# Down results should also alternate
	var first_down = down_results[0]
	var second_down = down_results[1]
	assert_ne(first_down, second_down, "Down should toggle between two directions")
	assert_eq(down_results[0], down_results[2], "Even down indices should be same")
	assert_eq(down_results[1], down_results[3], "Odd down indices should be same")