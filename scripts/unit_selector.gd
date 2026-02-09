class_name UnitSelector
extends RefCounted

## Handles unit selection and context menu options for player interaction.
## Determines if a unit can be selected and what actions are available (Move, Fight).


## Check if a unit at the given position can be selected by the current kingdom.
## Returns true if there's a friendly monster that hasn't acted yet.
## @param cursor_pos: Position to check
## @param current_kingdom: Kingdom index of the current player (0-3)
## @param monsters: Array of Monster instances
func can_select_unit(
	cursor_pos: Vector2i,
	current_kingdom: int,
	monsters: Array
) -> bool:
	# Find monster at cursor position
	var monster_at_cursor = _find_monster_at(cursor_pos, monsters)

	# No monster at position
	if monster_at_cursor == null:
		return false

	# Not our monster
	if monster_at_cursor.owner_index != current_kingdom:
		return false

	# Monster has already acted
	if monster_at_cursor.has_acted:
		return false

	return true


## Get available context menu options for the selected unit.
## Returns a Dictionary with action names as keys and true as values.
## Available actions: "Move", "Fight"
## @param unit_pos: Position of the selected unit
## @param current_kingdom: Kingdom index of the current player
## @param monsters: Array of Monster instances
## @param map: MapData instance for terrain/building checks
func get_context_menu_options(
	unit_pos: Vector2i,
	current_kingdom: int,
	monsters: Array,
	map: MapData
) -> Dictionary:
	var options = {}

	# Find the selected monster
	var selected_monster = _find_monster_at(unit_pos, monsters)

	# If no monster at position, return empty
	if selected_monster == null:
		return options

	# Move is always available for friendly monsters
	if selected_monster.owner_index == current_kingdom:
		options["Move"] = true

		# Check if there are adjacent enemies
		if _has_adjacent_enemy(unit_pos, current_kingdom, monsters):
			options["Fight"] = true

	return options


## Find a monster at the specified position.
## Returns the Monster instance or null if none found.
func _find_monster_at(pos: Vector2i, monsters: Array) -> Monster:
	for monster in monsters:
		if monster.position == pos:
			return monster
	return null


## Check if there are any enemy monsters adjacent to the given position.
## @param pos: Position to check around
## @param current_kingdom: Kingdom index to determine enemies
## @param monsters: Array of Monster instances
func _has_adjacent_enemy(
	pos: Vector2i,
	current_kingdom: int,
	monsters: Array
) -> bool:
	var neighbors = _get_hex_neighbors(pos)

	for neighbor_pos in neighbors:
		var monster = _find_monster_at(neighbor_pos, monsters)
		if monster != null and monster.owner_index != current_kingdom:
			# Found an enemy
			return true

	return false


## Get the 6 neighboring hexes in offset coordinates.
## Uses even-q offset coordinates (same as MovementRange).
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
