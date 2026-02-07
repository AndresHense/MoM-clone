extends Node2D

@onready var input_comp: InputComponent = $InputComponent
@onready var movement_comp: MovementComponent = $MovementComponent
@onready var border_comp: BorderComponent = $BorderComponent
@onready var tilemap: TileMapLayer = $TileMapLayer
@onready var camera: Camera2D = $Camera2D
@export var action_popup_scene: PackedScene = preload("res://scenes/action_popup.tscn")

var action_popup: ActionPopupComponent
var turn_ended: bool = false

var castle_atlas_coords: Vector2i = Vector2i(3, 2)  # Your castle coordinate
var castle_layer_index: int = 0  # Layer for "is_castle" bool (adjust according to TileSet)
var owner_layer_index: int = 1   # Layer for "owner" string

# Camera scroll settings
var camera_scroll_margin: float = 150.0  # Distance from edge to trigger scroll
var camera_target_position: Vector2 = Vector2.ZERO
var is_camera_scrolling: bool = false

func _ready() -> void:
	# Connect signals (decoupled)
	input_comp.move_requested.connect(movement_comp.try_move)
	movement_comp.position_changed.connect(_on_position_changed)
	
	# Find the first castle tile and start there
	var castle_coord = _find_first_castle()
	if castle_coord != null:
		movement_comp.center_on(castle_coord)
		print("Starting at castle: ", castle_coord)
	else:
		# Fallback to origin if no castle found
		movement_comp.center_on(Vector2i.ZERO)
		print("No castle found, starting at origin")

	# Setup responsive camera
	_setup_camera()
	
	# Handle viewport resize for responsive design
	get_viewport().size_changed.connect(_on_viewport_resized)

	action_popup = action_popup_scene.instantiate()
	action_popup.visible = false  # Ensure popup starts hidden
	add_child(action_popup)
	action_popup.popup_opened.connect(_open_sub_popup)
	action_popup.turn_ended.connect(_on_turn_ended)

func _find_first_castle() -> Variant:
	# Search for the first castle tile in the map
	var used_cells = tilemap.get_used_cells()
	for cell in used_cells:
		if tilemap.get_cell_atlas_coords(cell) == castle_atlas_coords:
			return cell
	return null

func _setup_camera() -> void:
	# Get the actual window size (not viewport size)
	var window_size = DisplayServer.window_get_size()
	var viewport_size = get_viewport().get_visible_rect().size
	
	# Calculate zoom to show more map on larger windows
	# Base window size is 1280x720
	var base_width = 1280.0
	var base_height = 720.0
	
	# Handle headless mode or invalid window size
	if window_size.x <= 0 or window_size.y <= 0:
		window_size = Vector2i(int(base_width), int(base_height))
	
	# Calculate how much the window has grown from base size
	var scale_x = window_size.x / base_width
	var scale_y = window_size.y / base_height
	
	# Use the smaller scale to maintain aspect ratio
	var scale_factor = min(scale_x, scale_y)
	
	# Prevent division by zero
	scale_factor = max(scale_factor, 0.1)
	
	# Adjust camera zoom: when window grows (scale > 1), zoom decreases to show more
	# When window doubles in size (scale = 2), zoom should be 0.5 to show 2x more map
	var zoom_factor = 1.0 / scale_factor
	
	# Clamp zoom to reasonable values (don't zoom out too much or in too much)
	zoom_factor = clamp(zoom_factor, 0.5, 2.0)
	
	camera.zoom = Vector2(zoom_factor, zoom_factor)
	
	# Always center camera on player at startup
	var player_world_pos = tilemap.map_to_local(movement_comp.player_coord)
	camera.position = player_world_pos
	camera_target_position = player_world_pos
	
	print("Camera at player pos: ", camera.position, " player coord: ", movement_comp.player_coord, " Zoom: ", zoom_factor)

func _on_viewport_resized() -> void:
	# Update camera when window changes size
	_setup_camera()
	
func _on_position_changed(coord: Vector2i) -> void:
	border_comp.update_border(coord, tilemap)
	
	# Calculate player world position
	var player_world_pos = tilemap.map_to_local(coord)
	
	# Check if player is near screen edge and scroll camera if needed
	_check_and_scroll_camera(player_world_pos)

func _check_and_scroll_camera(player_world_pos: Vector2) -> void:
	# Get visible area in world coordinates
	var viewport_size = get_viewport().get_visible_rect().size
	var visible_rect = Rect2(
		camera.position - (viewport_size / 2.0) / camera.zoom,
		viewport_size / camera.zoom
	)
	
	# Calculate margins
	var left_margin = visible_rect.position.x + camera_scroll_margin
	var right_margin = visible_rect.position.x + visible_rect.size.x - camera_scroll_margin
	var top_margin = visible_rect.position.y + camera_scroll_margin
	var bottom_margin = visible_rect.position.y + visible_rect.size.y - camera_scroll_margin
	
	# Determine if player is near any edge
	var near_left = player_world_pos.x < left_margin
	var near_right = player_world_pos.x > right_margin
	var near_top = player_world_pos.y < top_margin
	var near_bottom = player_world_pos.y > bottom_margin
	
	# If player is near edge, scroll camera
	if near_left or near_right or near_top or near_bottom:
		# Calculate scroll direction
		var scroll_offset = Vector2.ZERO
		
		if near_left:
			scroll_offset.x = -1
		elif near_right:
			scroll_offset.x = 1
		
		if near_top:
			scroll_offset.y = -1
		elif near_bottom:
			scroll_offset.y = 1
		
		# Move camera by one tile in that direction
		var tile_size = Vector2(138, 72)  # Hex tile dimensions
		camera_target_position = camera.position + scroll_offset * tile_size
		is_camera_scrolling = true
		
		# Smoothly interpolate camera to new position
		var tween = create_tween()
		tween.tween_property(camera, "position", camera_target_position, 0.3)
	else:
		# Player is not near edge, keep camera fixed
		is_camera_scrolling = false

func _input(event: InputEvent) -> void:
	# ... (resto)
	if event.is_action_pressed("open_popup"):  # J
		if not action_popup.visible:
			var is_on_castle = _check_castle_tile()
			var disabled = [not is_on_castle, false, false, false, false, false]  # Summon disabled if not on castle
			action_popup.open(disabled)


func _check_castle_tile() -> bool:
	var coord = movement_comp.player_coord
	if tilemap == null:
		return false
	# If there's no tile in that cell, avoid asking for atlas coords (avoids internal TileSet errors)
	if tilemap.get_cell_source_id(coord) == -1:
		return false
	var atlas_coords = tilemap.get_cell_atlas_coords(coord)
	if atlas_coords != castle_atlas_coords:
		return false
		
	var tile_data: TileData = tilemap.get_cell_tile_data(coord)  # No necesita layer si es TileMapLayer
	if tile_data == null:
		return false
	var is_castle = tile_data.get_custom_data("is_castle")
	
	return bool(is_castle)  # Convierte Variant a bool explícitamente


func _open_sub_popup(type: String) -> void:
	var sub_scene = load("res://scenes/" + type + "_popup.tscn")
	var sub_popup = sub_scene.instantiate()
	add_child(sub_popup)
	# sub_popup.open()  # If it has an open method

func _on_turn_ended() -> void:
	turn_ended = true
