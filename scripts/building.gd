class_name Building
extends RefCounted

## Building entity representing castles, fortresses, and towers.
## Buildings have ownership (kingdom or neutral) and strategic importance.


# Properties
var building_type: Enums.BuildingType
var position: Vector2i = Vector2i.ZERO
var owner_index: int = -1  # -1 = neutral, 0-3 = kingdom (Blue, Red, Green, Yellow)


## Initialize building with type, position, and owner
func init(type: Enums.BuildingType, pos: Vector2i, owner: int) -> void:
	building_type = type
	position = pos
	owner_index = owner


## Check if building is neutral (unowned)
func is_neutral() -> bool:
	return owner_index == -1


## Change building ownership
func set_owner(new_owner: int) -> void:
	owner_index = new_owner
