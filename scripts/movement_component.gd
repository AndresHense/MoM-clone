extends Node
class_name MovementComponent

@export var tilemap: TileMapLayer
@export var camera: Camera2D
@export var scroll_margin_pct: float = 0.15

var player_coord: Vector2i = Vector2i.ZERO

signal position_changed(new_coord: Vector2i)

# Cached local deltas by direction (key = CellNeighbor int)
var cached_deltas: Dictionary = {} # int → Vector2 (local delta to neighbor)

func _ready() -> void:
	_cache_neighbor_deltas()
	
func _cache_neighbor_deltas() -> void:
	cached_deltas.clear()
	var center_local = tilemap.map_to_local(player_coord)

	# Only the 4 directions we use (you can expand to 6)
	var directions = [
		TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE,   # up left
		TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE,   # up
		TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE,   # down right
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE  # down
	]
	
	for dir in directions:
		var neigh_coord = tilemap.get_neighbor_cell(player_coord, dir)
		if tilemap.get_cell_source_id(neigh_coord) != -1:
			var neigh_local = tilemap.map_to_local(neigh_coord)
			cached_deltas[dir] = neigh_local - center_local
		else:
			cached_deltas[dir] = Vector2.ZERO
			
func try_move(neighbor_dir: int) -> void:
	if not cached_deltas.has(neighbor_dir) or cached_deltas[neighbor_dir] == Vector2.ZERO:
		return
		
	var delta_local = cached_deltas[neighbor_dir]
	var current_local = tilemap.map_to_local(player_coord)
	var new_local = current_local + delta_local
	
	var new_coord = tilemap.local_to_map(new_local)
	
	if tilemap.get_cell_source_id(new_coord) == -1:
		return
	
	var new_world = tilemap.to_global(new_local)
	
	var vp_rect = get_viewport().get_visible_rect()
	var vp_size = vp_rect.size
	var margin = vp_size * scroll_margin_pct
	var deadzone = Rect2(camera.global_position - (vp_size / 2) + margin, vp_size - margin * 2)
	
	# Replace with this (manual clamp by axis):
	var clamped_pos = Vector2(
		clamp(new_world.x, deadzone.position.x, deadzone.position.x + deadzone.size.x),
		clamp(new_world.y, deadzone.position.y, deadzone.position.y + deadzone.size.y)
	)	
	var shift = clamped_pos - new_world
	tilemap.position += shift
	
	player_coord = new_coord
	position_changed.emit(new_coord)
	
func center_on(initial_coord: Vector2i) -> void:
	player_coord = initial_coord
	_cache_neighbor_deltas()  # Recalculate deltas from new initial position
	var center_local = tilemap.map_to_local(initial_coord)
	var center_world = tilemap.to_global(center_local)
	var shift = camera.global_position - center_world
	tilemap.position += shift
	position_changed.emit(initial_coord)
