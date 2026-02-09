class_name MovementController
extends RefCounted

## Handles movement mode for monsters.
## After selecting "Move" action, displays movement range, validates moves,
## and executes movement with has_acted flag.


# Signals
signal tower_occupied(building: Building, new_owner: int)


var _selected_monster: Monster
var _map: MapData
var _monsters: Array
var _movement_range_calculator: MovementRange
var _current_range: Dictionary = {}
var _previous_position: Vector2i  # For "Return" action
var _has_previewed: bool = false


func _init() -> void:
	_movement_range_calculator = MovementRange.new()


## Start movement mode for the selected monster.
## Calculates and stores the movement range based on monster's mobility and position.
## @param monster: The Monster instance to move
## @param map: MapData instance for terrain information
## @param monsters: Array of all Monster instances for collision detection
func start_movement(monster: Monster, map: MapData, monsters: Array) -> void:
	_selected_monster = monster
	_map = map
	_monsters = monsters
	_previous_position = monster.position  # Save original position
	_has_previewed = false

	# Separate monsters into enemy and friendly positions
	var enemy_positions = []
	var friendly_positions = []

	for m in monsters:
		if m == monster:
			# Skip the moving monster itself
			continue

		if m.owner_index == monster.owner_index:
			friendly_positions.append(m.position)
		else:
			enemy_positions.append(m.position)

	# Calculate movement range with unit collision
	_current_range = _movement_range_calculator.calculate_range_with_units(
		map,
		monster.position,
		monster.mobility,
		monster.movement_type,
		enemy_positions,
		friendly_positions
	)


## Get the calculated movement range.
## Returns a Dictionary mapping Vector2i positions to remaining movement points.
func get_movement_range() -> Dictionary:
	return _current_range


## Check if the monster can move to the specified position.
## Returns true if the position is within the calculated movement range.
## @param target_pos: The position to check
func can_move_to(target_pos: Vector2i) -> bool:
	return _current_range.has(target_pos)


## Preview movement to the target position (temporary).
## Updates monster position but does NOT mark as acted.
## Shows post-move context menu for player to confirm/cancel.
## Does nothing if target position is invalid.
## @param target_pos: The position to move to
func preview_move(target_pos: Vector2i) -> void:
	# Validate the move
	if not can_move_to(target_pos):
		# Invalid move - do nothing
		return

	# Execute the preview move
	_selected_monster.position = target_pos
	_has_previewed = true


## Confirm the previewed movement.
## Marks monster as acted. Called when player selects "OK" from post-move menu.
## Does nothing if no move was previewed.
## Also handles tower/fortress occupation if applicable.
func confirm_move() -> void:
	if not _has_previewed:
		# No preview to confirm
		return

	# Check for building occupation
	_check_and_occupy_building()

	# Mark monster as acted
	_selected_monster.has_acted = true


## Undo the previewed movement and return to original position.
## Called when player selects "Return" from post-move menu.
## Does NOT mark monster as acted.
func return_to_previous_position() -> void:
	_selected_monster.position = _previous_position
	_has_previewed = false


## Get available post-move context menu options.
## Returns a Dictionary with action names as keys.
## Available actions: "OK" (always), "Fight" (if adjacent enemy), "Return" (always)
func get_post_move_menu_options() -> Dictionary:
	var options = {}

	# OK and Return are always available
	options["OK"] = true
	options["Return"] = true

	# Check if there are adjacent enemies
	if _has_adjacent_enemy(_selected_monster.position):
		options["Fight"] = true

	return options


## Check if there are any enemy monsters adjacent to the current monster position.
func _has_adjacent_enemy(pos: Vector2i) -> bool:
	var neighbors = _get_hex_neighbors(pos)

	for neighbor_pos in neighbors:
		var monster = _find_monster_at(neighbor_pos)
		if monster != null and monster.owner_index != _selected_monster.owner_index:
			# Found an enemy
			return true

	return false


## Find a monster at the specified position.
func _find_monster_at(pos: Vector2i) -> Monster:
	for monster in _monsters:
		if monster.position == pos:
			return monster
	return null


## Get the 6 neighboring hexes in even-q offset coordinates.
func _get_hex_neighbors(pos: Vector2i) -> Array[Vector2i]:
	var neighbors: Array[Vector2i] = []
	var x = pos.x
	var y = pos.y

	# Use even-q offset coordinates
	if x % 2 == 0:
		# Even column
		neighbors = [
			Vector2i(x + 1, y),      # right
			Vector2i(x, y + 1),      # down-right
			Vector2i(x - 1, y + 1),  # down-left
			Vector2i(x - 1, y),      # left
			Vector2i(x - 1, y - 1),  # up-left
			Vector2i(x, y - 1),      # up-right
		]
	else:
		# Odd column
		neighbors = [
			Vector2i(x + 1, y),      # right
			Vector2i(x + 1, y + 1),  # down-right
			Vector2i(x, y + 1),      # down-left
			Vector2i(x - 1, y),      # left
			Vector2i(x, y - 1),      # up-left
			Vector2i(x + 1, y - 1),  # up-right
		]

	return neighbors


## Check if there's a capturable building at monster's position and occupy it.
## Only towers and fortresses can be captured.
## Castles cannot be captured.
func _check_and_occupy_building() -> void:
	# Get building at current position
	var building = _map.get_building_at(_selected_monster.position)

	# No building at position
	if building == null:
		return

	# Castle cannot be captured
	if building.building_type == Enums.BuildingType.CASTLE:
		return

	# Already owned by this kingdom - no occupation
	if building.owner_index == _selected_monster.owner_index:
		return

	# Building is neutral or enemy - capture it!
	# (Towers and Fortresses can be captured)
	if building.building_type == Enums.BuildingType.TOWER or \
	   building.building_type == Enums.BuildingType.FORTRESS:
		building.set_owner(_selected_monster.owner_index)
		tower_occupied.emit(building, _selected_monster.owner_index)
