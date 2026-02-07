extends Node
class_name InputComponent

signal move_requested(neighbor_dir: int)

# Variables to remember toggle state (for vertical direction)
var last_up_was_right: bool = false     # true = right, false = left

func _input(event: InputEvent) -> void:
	if get_parent().action_popup.visible: return  # Blocks movement if popup is open
	if event.is_action_pressed("left"):
		move_requested.emit(TileSet.CELL_NEIGHBOR_LEFT_SIDE)
	elif event.is_action_pressed("right"): # D / → → east/right
		move_requested.emit(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	elif event.is_action_pressed("up"):    # W / ↑ → northeast (typical pointy-top)
		if last_up_was_right:
			move_requested.emit(TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE)  # or TOP_RIGHT_SIDE if your stagger prefers it
		else:
			move_requested.emit(TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE)  # or TOP_RIGHT_SIDE if your stagger prefers it
		last_up_was_right = not last_up_was_right
	elif event.is_action_pressed("down"):  # S / ↓ → southwest
		if last_up_was_right:
			move_requested.emit(TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE)  # or BOTTOM_RIGHT_SIDE if your stagger prefers it
		else:
			move_requested.emit(TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE)  # or BOTTOM_RIGHT_SIDE if your stagger prefers it
		last_up_was_right = not last_up_was_right
