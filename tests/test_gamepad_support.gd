extends GutTest

# Test suite for gamepad/controller support
# Task T1.2.4 - Add gamepad/controller support

# Note: JoystickList constants are not available in headless testing,
# so these tests verify the existence of gamepad properties and logic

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
	
	# Disable cooldown for testing
	input_component.input_cooldown = 0.0

func test_gamepad_enabled_property_exists():
	var input = InputComponent.new()
	assert_true(input.get("gamepad_enabled") != null,
		"InputComponent should have gamepad_enabled property")

func test_gamepad_enabled_default():
	var input = InputComponent.new()
	assert_true(input.gamepad_enabled,
		"Gamepad should be enabled by default")

func test_gamepad_can_be_disabled():
	var input = InputComponent.new()
	input.gamepad_enabled = false
	assert_false(input.gamepad_enabled,
		"Gamepad should be able to be disabled")

func test_gamepad_deadzone_exists():
	var input = InputComponent.new()
	assert_true(input.get("gamepad_deadzone") != null,
		"InputComponent should have gamepad_deadzone property")

func test_gamepad_deadzone_default():
	var input = InputComponent.new()
	assert_true(input.gamepad_deadzone > 0.0,
		"Gamepad deadzone should be positive")
	assert_true(input.gamepad_deadzone < 1.0,
		"Gamepad deadzone should be normalized (0-1)")

func test_joystick_mappings_exist():
	var input = InputComponent.new()
	assert_true(input.get("joystick_mappings") != null,
		"InputComponent should have joystick_mappings")

func test_dpad_mappings_exist():
	var input = InputComponent.new()
	assert_true(input.get("dpad_mappings") != null,
		"InputComponent should have dpad_mappings")

func test_button_mappings_exist():
	var input = InputComponent.new()
	assert_true(input.get("button_mappings") != null,
		"InputComponent should have button_mappings")

func test_joystick_mapping_structure():
	# Verify joystick mappings have correct structure
	var input = InputComponent.new()
	var mappings = input.joystick_mappings
	
	assert_true(mappings.has("left_x"), "Should have left_x mapping")
	assert_true(mappings.has("left_y"), "Should have left_y mapping")
	
	var left_x = mappings.left_x
	assert_true(left_x.has("negative"), "left_x should have negative")
	assert_true(left_x.has("positive"), "left_x should have positive")

func test_dpad_mapping_contains_directions():
	var input = InputComponent.new()
	var mappings = input.dpad_mappings
	
	# Verify mappings have values
	assert_true(mappings.size() > 0, "D-pad should have mappings")

func test_button_mapping_contains_actions():
	var input = InputComponent.new()
	var mappings = input.button_mappings
	
	# Verify button mappings exist
	assert_true(mappings.size() > 0, "Should have button mappings")

func test_handle_joystick_method_exists():
	var input = InputComponent.new()
	assert_true(input.has_method("_handle_joystick_motion"),
		"InputComponent should have _handle_joystick_motion method")
	assert_true(input.has_method("_handle_joystick_button"),
		"InputComponent should have _handle_joystick_button method")

func test_gamepad_properties_are_numeric():
	var input = InputComponent.new()
	
	# Verify gamepad_deadzone is numeric
	assert_true(typeof(input.gamepad_deadzone) == TYPE_FLOAT,
		"gamepad_deadzone should be a float")
	
	# Verify gamepad_enabled is boolean
	assert_true(typeof(input.gamepad_enabled) == TYPE_BOOL,
		"gamepad_enabled should be a boolean")