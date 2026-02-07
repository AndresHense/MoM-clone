extends Node
class_name MovementComponent

@export var tilemap: TileMapLayer
@export var camera: Camera2D
@export var scroll_margin_pct: float = 0.15

# Camera transition properties
@export var camera_transition_duration: float = 0.0
@export var camera_transition_ease: int = Tween.EASE_OUT

var player_coord: Vector2i = Vector2i.ZERO

signal position_changed(new_coord: Vector2i)

# Cached local deltas by direction (key = CellNeighbor int)
var cached_deltas: Dictionary = {} # int → Vector2 (local delta to neighbor)

# Internal storage for test injection
var _test_tilemap: Variant = null
var _test_camera: Variant = null

func _ready() -> void:
	if tilemap != null:
		_cache_neighbor_deltas()
	
func _get_tilemap() -> Variant:
	return _test_tilemap if _test_tilemap != null else tilemap

func _get_camera() -> Variant:
	return _test_camera if _test_camera != null else camera

func _cache_neighbor_deltas() -> void:
	cached_deltas.clear()
	
	var current_tilemap = _get_tilemap()
	
	# Validate tilemap exists before caching
	if current_tilemap == null:
		push_warning("MovementComponent: tilemap is null, cannot cache neighbor deltas")
		return
	
	var center_local = current_tilemap.map_to_local(player_coord)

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
		var neigh_coord = current_tilemap.get_neighbor_cell(player_coord, dir)
		if current_tilemap.get_cell_source_id(neigh_coord) != -1:
			var neigh_local = current_tilemap.map_to_local(neigh_coord)
			cached_deltas[dir] = neigh_local - center_local
		else:
			cached_deltas[dir] = Vector2.ZERO
			
func try_move(neighbor_dir: int) -> void:
	if not _is_movement_valid(neighbor_dir):
		return
		
	var current_tilemap = _get_tilemap()
	var delta_local = cached_deltas[neighbor_dir]
	var current_local = current_tilemap.map_to_local(player_coord)
	var new_local = current_local + delta_local
	
	var new_coord = current_tilemap.local_to_map(new_local)
	
	if current_tilemap.get_cell_source_id(new_coord) == -1:
		return
	
	var new_world = current_tilemap.to_global(new_local)
	
	var current_camera = _get_camera()
	
	# Only calculate camera scroll if viewport and camera are available
	if get_viewport() != null and current_camera != null:
		var vp_rect = get_viewport().get_visible_rect()
		var vp_size = vp_rect.size
		var margin = vp_size * scroll_margin_pct
		var deadzone = Rect2(current_camera.global_position - (vp_size / 2) + margin, vp_size - margin * 2)
		
		# Replace with this (manual clamp by axis):
		var clamped_pos = Vector2(
			clamp(new_world.x, deadzone.position.x, deadzone.position.x + deadzone.size.x),
			clamp(new_world.y, deadzone.position.y, deadzone.position.y + deadzone.size.y)
		)
		var shift = clamped_pos - new_world
		current_tilemap.position += shift
	
	player_coord = new_coord
	position_changed.emit(new_coord)
	
func _is_movement_valid(neighbor_dir: int) -> bool:
	var current_tilemap = _get_tilemap()
	
	# Check if direction is cached and has valid delta
	if not cached_deltas.has(neighbor_dir) or cached_deltas[neighbor_dir] == Vector2.ZERO:
		return false
	
	# Check if target tile exists and is valid
	var new_coord = _calculate_target_coord(neighbor_dir)
	if new_coord == player_coord:  # No movement calculated
		return false
	
	return current_tilemap.get_cell_source_id(new_coord) != -1

func _calculate_target_coord(neighbor_dir: int) -> Vector2i:
	var current_tilemap = _get_tilemap()
	var delta_local = cached_deltas.get(neighbor_dir, Vector2.ZERO)
	if delta_local == Vector2.ZERO:
		return player_coord
	
	var current_local = current_tilemap.map_to_local(player_coord)
	var new_local = current_local + delta_local
	return current_tilemap.local_to_map(new_local)

func center_on(initial_coord: Vector2i) -> void:
	player_coord = initial_coord
	_cache_neighbor_deltas()  # Recalculate deltas from new initial position
	var current_tilemap = _get_tilemap()
	var current_camera = _get_camera()
	var center_local = current_tilemap.map_to_local(initial_coord)
	var center_world = current_tilemap.to_global(center_local)
	var shift = current_camera.global_position - center_world
	current_tilemap.position += shift
	position_changed.emit(initial_coord)

# Testing interface - allows injection of test doubles
func set_tilemap_for_testing(test_tilemap: Variant) -> void:
	_test_tilemap = test_tilemap

func set_camera_for_testing(test_camera: Variant) -> void:
	_test_camera = test_camera
