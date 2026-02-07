extends Node

var _empty: bool = false
var _atlas_coords: Vector2i = Vector2i.ZERO
var _custom_data = null

func _init(empty: bool=false, atlas: Vector2i=Vector2i.ZERO, data=null) -> void:
	_empty = empty
	_atlas_coords = atlas
	_custom_data = data

func get_cell_source_id(coord: Vector2i) -> int:
	if _empty:
		return -1
	return 0

func get_cell_atlas_coords(coord: Vector2i) -> Vector2i:
	return _atlas_coords

func get_cell_custom_data(layer: int, coord: Vector2i):
	return _custom_data
