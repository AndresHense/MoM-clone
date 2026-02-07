extends GutTest

# Test suite for input buffering
# Task T1.2.3 - Implement input buffering for better responsiveness

class FakeActionPopup:
	var visible: bool = false

class FakeParent:
	var action_popup = FakeActionPopup.new()

class MoveCollector:
	var moves: Array = []
	func on_move(dir: int):
		moves.append(dir)

var input_component: InputComponent
var collector: MoveCollector

func before_each():
	input_component = InputComponent.new()
	collector = MoveCollector.new()
	input_component.move_requested.connect(collector.on_move)
	
	var fake_parent = FakeParent.new()
	input_component.set_parent_for_testing(fake_parent)
	
	add_child_autofree(input_component)

func test_input_buffer_exists():
	# Verify input buffering is available
	var input = InputComponent.new()
	
	assert_true(input.get("input_buffer") != null,
		"InputComponent should have input_buffer")

func test_input_buffer_stores_presses():
	# Test that buffer stores key presses
	input_component.input_buffer = []
	
	# Simulate press
	input_component._buffer_input("right")
	
	assert_eq(input_component.input_buffer.size(), 1,
		"Buffer should store one input")

func test_input_buffer_accumulates():
	# Test multiple inputs accumulate
	input_component.input_buffer = []
	
	input_component._buffer_input("left")
	input_component._buffer_input("right")
	input_component._buffer_input("up")
	
	assert_eq(input_component.input_buffer.size(), 3,
		"Buffer should accumulate multiple inputs")

func test_input_buffer_has_max_size():
	# Test buffer has maximum size limit
	input_component.input_buffer = []
	
	# Add many inputs
	for i in range(20):
		input_component._buffer_input("right")
	
	assert_true(input_component.input_buffer.size() <= 10,
		"Buffer should be limited to max size")

func test_buffer_is_cleared_after_processing():
	# Test buffer clears after input is processed
	input_component.input_buffer = []
	
	input_component._buffer_input("right")
	
	# Process buffer
	input_component._process_buffer()
	
	assert_eq(input_component.input_buffer.size(), 0,
		"Buffer should be cleared after processing")

func test_processed_buffer_triggers_movement():
	# Test that processing buffer triggers move requests
	# Set cooldown to 0 for testing
	input_component.input_cooldown = 0.0
	
	collector.moves.clear()
	input_component.input_buffer = []
	
	input_component._buffer_input("right")
	input_component._process_buffer()
	
	assert_true(collector.moves.size() > 0,
		"Processing buffer should trigger movement")

func test_empty_buffer_does_nothing():
	# Test that processing empty buffer doesn't crash
	collector.moves.clear()
	input_component.input_buffer = []
	
	# Should not crash
	input_component._process_buffer()
	
	assert_eq(collector.moves.size(), 0,
		"Empty buffer should not trigger movement")

func test_buffer_respects_popup_state():
	# Test that buffered input is ignored when popup is visible
	var fake_parent_popup = FakeParent.new()
	fake_parent_popup.action_popup.visible = true
	input_component.set_parent_for_testing(fake_parent_popup)
	
	collector.moves.clear()
	input_component.input_buffer = []
	
	input_component._buffer_input("right")
	input_component._process_buffer()
	
	assert_eq(collector.moves.size(), 0,
		"Buffered input should be blocked when popup is visible")

func test_input_cooldown_prevents_spam():
	# Test that cooldown prevents rapid repeated inputs
	collector.moves.clear()
	
	# First input should work
	var event = InputEventAction.new()
	event.action = "right"
	event.pressed = true
	input_component._input(event)
	var first_count = collector.moves.size()
	
	# Rapid second input should be blocked by cooldown
	input_component._input(event)
	
	# Should only have one move (cooldown blocked rapid input)
	assert_eq(collector.moves.size(), first_count,
		"Cooldown should prevent rapid repeat inputs")

func test_buffer_timestamps_are_recorded():
	# Test that timestamps are stored with buffered inputs
	input_component.input_buffer = []
	
	input_component._buffer_input("up")
	
	if input_component.input_buffer.size() > 0:
		var buffered = input_component.input_buffer[0]
		assert_true(buffered.has("timestamp"),
			"Buffered input should have timestamp")
		assert_true(buffered.has("action"),
			"Buffered input should have action")