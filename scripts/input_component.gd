extends Node
class_name InputComponent

signal move_requested(neighbor_dir: int)

# Direct mapping for vertical movement (no toggle)
# Up → TOP_RIGHT_SIDE (northeast)
# Down → BOTTOM_LEFT_SIDE (southwest)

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
	"up": TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE,
	"down": TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE
}

# Internal storage for test injection
var _test_parent: Variant = null

func _input(event: InputEvent) -> void:
	var parent = _get_parent()
	if parent != null and parent.action_popup.visible:
		return  # Blocks movement if popup is open
	
	# Check each action mapping
	for action_name in action_mappings:
		var mapped_key = action_mappings[action_name]
		if event.is_action_pressed(mapped_key):
			move_requested.emit(direction_mappings[action_name])
			return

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

func get_mapped_action(action: String) -> String:
	return action_mappings.get(action, "")
