extends Node
class_name InputComponent

signal move_requested(neighbor_dir: int)

# Direct mapping for vertical movement (no toggle)
# Up → TOP_RIGHT_SIDE (northeast)
# Down → BOTTOM_LEFT_SIDE (southwest)

# Internal storage for test injection
var _test_parent: Variant = null

func _input(event: InputEvent) -> void:
	var parent = _get_parent()
	if parent != null and parent.action_popup.visible:
		return  # Blocks movement if popup is open
	
	if event.is_action_pressed("left"):
		move_requested.emit(TileSet.CELL_NEIGHBOR_LEFT_SIDE)
	elif event.is_action_pressed("right"):
		move_requested.emit(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	elif event.is_action_pressed("up"):
		# Direct mapping: Up always goes TOP_RIGHT_SIDE
		move_requested.emit(TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE)
	elif event.is_action_pressed("down"):
		# Direct mapping: Down always goes BOTTOM_LEFT_SIDE
		move_requested.emit(TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE)

func _get_parent() -> Variant:
	return _test_parent if _test_parent != null else get_parent()

# Testing interface - allows injection of test doubles
func set_parent_for_testing(test_parent: Variant) -> void:
	_test_parent = test_parent
