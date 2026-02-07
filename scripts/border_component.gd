extends Line2D
class_name BorderComponent

@export var hex_width: float = 138.0   # Hex width (from flat vertex to opposite flat vertex)
@export var hex_height: float = 72.0   # Height (from point to point)

func _ready() -> void:
	width = 4.0
	default_color = Color.WHITE
	antialiased = true
	z_index = 10

func update_border(coord: Vector2i, tilemap: TileMapLayer) -> void:
	if coord == null:
		push_warning("BorderComponent.update_border called with null 'coord'")
		return

	if tilemap == null:
		push_warning("BorderComponent.update_border called with null 'tilemap'")
		return

	var center = tilemap.to_global(tilemap.map_to_local(coord))
	position = center  # The Line2D positions itself at the center of the hex

	var points: PackedVector2Array = PackedVector2Array()
	
	# Pointy-top: starts at top point (30°), rotates 60° each vertex
	var outer_radius = hex_width / 2.0          # Radius to vertex (width/2)
	var inner_radius = hex_height / 2.0         # Adjust if TileSet isn't perfect √3 ratio
	
	for i in range(6):
		var angle_deg = 30.0 + (i * 60.0)       # 30° start for point up
		var angle_rad = deg_to_rad(angle_deg)
		var x = outer_radius * cos(angle_rad)
		var y = inner_radius * sin(angle_rad)   # In pointy-top, y uses outer_radius (approx)
		points.append(Vector2(x, y))
	
	# Close the polygon
	points.append(points[0])
	
	self.points = points
