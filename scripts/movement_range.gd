class_name MovementRange
extends RefCounted

## Calculates movement range for units on a hex map using BFS (Breadth-First Search).
## Takes into account terrain movement costs, mobility, and movement type.


## Calculate the reachable hexes from a starting position.
## Returns a Dictionary mapping Vector2i positions to remaining movement points.
## @param map: The MapData instance containing terrain information
## @param start: Starting hex position
## @param mobility: Movement points available (monster's mobility stat)
## @param movement_type: TerrainData.MovementType enum value
func calculate_range(
	map: MapData,
	start: Vector2i,
	mobility: int,
	movement_type: TerrainData.MovementType
) -> Dictionary:
	return calculate_range_with_units(map, start, mobility, movement_type, [], [])


## Calculate the reachable hexes considering unit positions (collision).
## Enemy units block movement completely.
## Friendly units can be passed through but not stopped on (except buildings).
## @param map: The MapData instance containing terrain information
## @param start: Starting hex position
## @param mobility: Movement points available
## @param movement_type: TerrainData.MovementType enum value
## @param enemy_positions: Array of Vector2i positions occupied by enemy units
## @param friendly_positions: Array of Vector2i positions occupied by friendly units
func calculate_range_with_units(
	map: MapData,
	start: Vector2i,
	mobility: int,
	movement_type: TerrainData.MovementType,
	enemy_positions: Array,
	friendly_positions: Array
) -> Dictionary:
	var result = {}

	# Validate inputs
	if mobility < 0:
		return result

	if not map.is_valid_hex(start):
		return result

	# Convert position arrays to Sets for fast lookup
	var enemy_set = {}
	for pos in enemy_positions:
		enemy_set[pos] = true

	var friendly_set = {}
	for pos in friendly_positions:
		friendly_set[pos] = true

	# BFS queue: each entry is [position: Vector2i, remaining_mobility: int]
	var queue = [[start, mobility]]
	var visited = {start: mobility}

	while queue.size() > 0:
		var current = queue.pop_front()
		var current_pos = current[0]
		var current_mobility = current[1]

		# Determine if we can stop at this position
		var can_stop = true

		# Can't stop on friendly units (unless it's a building or starting pos)
		if friendly_set.has(current_pos) and current_pos != start:
			var building = map.get_building_at(current_pos)
			if building == null:
				# No building, can't stop on friendly unit
				can_stop = false

		# Add to result if we can stop here
		if can_stop:
			result[current_pos] = current_mobility

		# If no mobility left, can't explore further
		if current_mobility <= 0:
			continue

		# Check all 6 hex neighbors
		var neighbors = _get_hex_neighbors(current_pos)

		for neighbor_pos in neighbors:
			# Skip if out of bounds
			if not map.is_valid_hex(neighbor_pos):
				continue

			# Skip if enemy unit (blocks completely)
			if enemy_set.has(neighbor_pos):
				continue

			# Get terrain at neighbor
			var terrain = map.get_terrain(neighbor_pos)
			if terrain == -1:
				continue

			# Get movement cost for this terrain type
			var cost = TerrainData.get_movement_cost(terrain, movement_type)

			# Skip if impassable
			if cost < 0:
				continue

			# Calculate remaining mobility after moving to neighbor
			var remaining = current_mobility - cost

			# Skip if not enough mobility to enter
			if remaining < 0:
				continue

			# If we haven't visited this hex yet, or found a better path
			if not visited.has(neighbor_pos) or visited[neighbor_pos] < remaining:
				visited[neighbor_pos] = remaining
				queue.append([neighbor_pos, remaining])

	return result


## Get the 6 neighboring hexes in axial coordinates.
## Hex neighbors (even-q offset coordinates):
## - For even columns (q % 2 == 0): neighbors offset by [(1,0), (0,1), (-1,1), (-1,0), (-1,-1), (0,-1)]
## - For odd columns (q % 2 == 1): neighbors offset by [(1,0), (1,1), (0,1), (-1,0), (0,-1), (1,-1)]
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
