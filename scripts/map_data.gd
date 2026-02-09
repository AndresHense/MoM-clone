class_name MapData
extends RefCounted

## Hex map data structure for Master of Monsters.
## Stores terrain types, building positions, and kingdom starting positions
## on a 2D hexagonal grid.


## Name of this map
var map_name: String = ""

## Size of the map in hexes (width x height)
var map_size: Vector2i = Vector2i.ZERO

## Flattened 2D array storing terrain types
## Access via index = y * width + x
var _terrain_grid: Array[int] = []

## Dictionary mapping Vector2i positions to Building instances
var building_positions: Dictionary = {}

## Dictionary mapping kingdom index (0-3) to starting Vector2i position
var starting_positions: Dictionary = {}


## Initialize the map with a given name and size.
## All terrain defaults to PLAIN.
func initialize(name: String, size: Vector2i) -> void:
	map_name = name
	map_size = size

	# Initialize terrain grid with all PLAIN terrain
	_terrain_grid.clear()
	_terrain_grid.resize(size.x * size.y)
	for i in range(_terrain_grid.size()):
		_terrain_grid[i] = TerrainData.TerrainType.PLAIN


## Get the terrain type at a given hex position.
## Returns -1 if position is out of bounds.
func get_terrain(pos: Vector2i) -> int:
	if not is_valid_hex(pos):
		return -1

	var index := _pos_to_index(pos)
	return _terrain_grid[index]


## Set the terrain type at a given hex position.
## Does nothing if position is out of bounds.
func set_terrain(pos: Vector2i, terrain_type: TerrainData.TerrainType) -> void:
	if not is_valid_hex(pos):
		return

	var index := _pos_to_index(pos)
	_terrain_grid[index] = terrain_type


## Check if a hex position is within the map bounds.
func is_valid_hex(pos: Vector2i) -> bool:
	if map_size.x == 0 or map_size.y == 0:
		return false

	return pos.x >= 0 and pos.x < map_size.x and pos.y >= 0 and pos.y < map_size.y


## Add a building to the map at its position.
func add_building(building: Building) -> void:
	building_positions[building.position] = building


## Get the building at a given position, or null if none.
func get_building_at(pos: Vector2i) -> Building:
	if building_positions.has(pos):
		return building_positions[pos]
	return null


## Set the starting position for a kingdom.
## @param kingdom_index: 0=Blue, 1=Red, 2=Green, 3=Yellow
func set_starting_position(kingdom_index: int, pos: Vector2i) -> void:
	starting_positions[kingdom_index] = pos


## Get the starting position for a kingdom, or null if not set.
func get_starting_position(kingdom_index: int) -> Variant:
	if starting_positions.has(kingdom_index):
		return starting_positions[kingdom_index]
	return null


#region Private helpers

## Convert 2D position to 1D array index
func _pos_to_index(pos: Vector2i) -> int:
	return pos.y * map_size.x + pos.x

#endregion
