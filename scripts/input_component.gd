extends Node
class_name InputComponent

signal move_requested(neighbor_dir: int)

# Zigzag vertical movement toggle
# Up → alternates between TOP_RIGHT and TOP_LEFT
# Down → alternates between BOTTOM_LEFT and BOTTOM_RIGHT
var _last_up_was_right: bool = false

# Action remapping support
var action_mappings: Dictionary = {
	"left": "left",
	"right": "right",
	"up": "up",
	"down": "down"
}

# Direction mappings for each action
var direction_mappings: Dictionary = {
	"left": TileSet.CELL_NEIGHBOR_LEFT_SIDE,
	"right": TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
	"up_right": TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE,
	"up_left": TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE,
	"down_left": TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE,
	"down_right": TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE
}

# Input buffering
var input_buffer: Array = []
var buffer_max_size: int = 10
var input_cooldown: float = 0.15
var _last_input_time: float = 0.0

# Gamepad support
var gamepad_enabled: bool = true
var gamepad_deadzone: float = 0.3

# Gamepad mappings
var joystick_mappings: Dictionary = {
	"left_x": {
		"negative": "left",
		"positive": "right"
	},
	"left_y": {
		"negative": "up",
		"positive": "down"
	}
}

var dpad_mappings: Dictionary = {
	12: "up",   # BUTTON_DPAD_UP
	13: "down", # BUTTON_DPAD_DOWN
	14: "left", # BUTTON_DPAD_LEFT
	15: "right" # BUTTON_DPAD_RIGHT
}

var button_mappings: Dictionary = {
	0: "right", # BUTTON_A
	2: "up",    # BUTTON_X
	3: "left",  # BUTTON_Y
	1: "down"   # BUTTON_B
}

# Internal storage for test injection
var _test_parent: Variant = null

func _input(event: InputEvent) -> void:
	var parent = _get_parent()
	if parent != null and parent.action_popup.visible:
		return  # Blocks movement if popup is open
	
	# Handle gamepad input
	if gamepad_enabled:
		if event is InputEventJoypadMotion:
			_handle_joystick_motion(event)
			return
		elif event is InputEventJoypadButton:
			_handle_joystick_button(event)
			return
	
	# Check cooldown
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - _last_input_time < input_cooldown:
		return
	
	_last_input_time = current_time
	
	# Check keyboard input with zigzag for vertical
	if event.is_action_pressed(action_mappings.left):
		move_requested.emit(direction_mappings.left)
	elif event.is_action_pressed(action_mappings.right):
		move_requested.emit(direction_mappings.right)
	elif event.is_action_pressed(action_mappings.up):
		if _last_up_was_right:
			move_requested.emit(direction_mappings.up_left)
		else:
			move_requested.emit(direction_mappings.up_right)
		_last_up_was_right = not _last_up_was_right
	elif event.is_action_pressed(action_mappings.down):
		# Down goes INVERSE of up toggle (to return to original position)
		if _last_up_was_right:
			move_requested.emit(direction_mappings.down_left)
		else:
			move_requested.emit(direction_mappings.down_right)

func _handle_joystick_motion(event: InputEventJoypadMotion) -> void:
	var parent = _get_parent()
	if parent != null and parent.action_popup.visible:
		return
	
	var axis_name = ""
	match event.axis:
		0:  # AXIS_LEFT_X
			axis_name = "left_x"
		1:  # AXIS_LEFT_Y
			axis_name = "left_y"
		_:
			return
	
	var mapping = joystick_mappings.get(axis_name, {})
	if mapping.is_empty():
		return
	
	var abs_value = abs(event.axis_value)
	if abs_value < gamepad_deadzone:
		return
	
	# Check cooldown
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - _last_input_time < input_cooldown:
		return
	
	_last_input_time = current_time
	
	if axis_name == "left_y":
		if event.axis_value < 0:
			# Up - zigzag
			if _last_up_was_right:
				move_requested.emit(direction_mappings.up_left)
			else:
				move_requested.emit(direction_mappings.up_right)
			_last_up_was_right = not _last_up_was_right
		elif event.axis_value > 0:
			# Down - goes INVERSE of up toggle (to return to original)
			if _last_up_was_right:
				move_requested.emit(direction_mappings.down_left)
			else:
				move_requested.emit(direction_mappings.down_right)
	else:
		if event.axis_value < 0:
			move_requested.emit(direction_mappings.left)
		elif event.axis_value > 0:
			move_requested.emit(direction_mappings.right)

func _handle_joystick_button(event: InputEventJoypadButton) -> void:
	var parent = _get_parent()
	if parent != null and parent.action_popup.visible:
		return
	
	if not event.pressed:
		return
	
	# Check D-pad
	var action = dpad_mappings.get(event.button_index, "")
	if action != "":
		_handle_vertical_direction(action)
		return
	
	# Check face buttons
	action = button_mappings.get(event.button_index, "")
	if action != "":
		if action == "up":
			if _last_up_was_right:
				move_requested.emit(direction_mappings.up_left)
			else:
				move_requested.emit(direction_mappings.up_right)
			_last_up_was_right = not _last_up_was_right
		elif action == "down":
			# Down goes INVERSE of up toggle (to return to original)
			if _last_up_was_right:
				move_requested.emit(direction_mappings.down_left)
			else:
				move_requested.emit(direction_mappings.down_right)
		elif action == "left":
			move_requested.emit(direction_mappings.left)
		elif action == "right":
			move_requested.emit(direction_mappings.right)

func _handle_vertical_direction(action: String) -> void:
	if action == "up":
		if _last_up_was_right:
			move_requested.emit(direction_mappings.up_left)
		else:
			move_requested.emit(direction_mappings.up_right)
		_last_up_was_right = not _last_up_was_right
	elif action == "down":
		# Down goes INVERSE of up toggle (to return to original)
		if _last_up_was_right:
			move_requested.emit(direction_mappings.down_left)
		else:
			move_requested.emit(direction_mappings.down_right)

func _get_parent() -> Variant:
	return _test_parent if _test_parent != null else get_parent()

# Testing interface - allows injection of test doubles
func set_parent_for_testing(test_parent: Variant) -> void:
	_test_parent = test_parent

# Action remapping interface
func remap_action(action: String, new_key: String) -> void:
	if action_mappings.has(action):
		action_mappings[action] = new_key

func reset_to_defaults() -> void:
	action_mappings = {
		"left": "left",
		"right": "right",
		"up": "up",
		"down": "down"
	}
	_last_up_was_right = false

func get_mapped_action(action: String) -> String:
	return action_mappings.get(action, "")

# Input buffering interface
func _buffer_input(action: String) -> void:
	if input_buffer.size() >= buffer_max_size:
		input_buffer.pop_front()
	
	var timestamp = Time.get_ticks_msec()
	input_buffer.append({
		"action": action,
		"timestamp": timestamp
	})

func _process_buffer() -> void:
	var parent = _get_parent()
	if parent != null and parent.action_popup.visible:
		input_buffer.clear()
		return
	
	var current_time = Time.get_ticks_msec() / 1000.0
	
	for item in input_buffer:
		var action = item.action
		var timestamp = item.timestamp
		
		# Check cooldown
		var item_time = timestamp / 1000.0
		if current_time - item_time >= input_cooldown:
			# Apply zigzag for vertical movements
			if action == "up":
				if _last_up_was_right:
					move_requested.emit(direction_mappings.up_left)
				else:
					move_requested.emit(direction_mappings.up_right)
				_last_up_was_right = not _last_up_was_right
			elif action == "down":
				# Down goes INVERSE of up toggle (to return to original)
				if _last_up_was_right:
					move_requested.emit(direction_mappings.down_left)
				else:
					move_requested.emit(direction_mappings.down_right)
			elif direction_mappings.has(action):
				move_requested.emit(direction_mappings[action])
	
	input_buffer.clear()
