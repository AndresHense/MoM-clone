class_name Force
extends RefCounted

## Elemental guardian forces (Fire, Air, Earth, Water) summoned by masters.
## Forces have fixed HP that does NOT recover after battle, making them strategic resources.


# Instance properties
var force_type: Enums.ForceType
var hp: int = 100
var max_hp: int = 100
var weapon: Enums.WeaponType
var owner_index: int = 0  # Kingdom 0-3 (Blue, Red, Green, Yellow)


## Get static configuration for a force type
static func get_force_config(type: Enums.ForceType) -> Dictionary:
	match type:
		Enums.ForceType.FIRE:
			return {
				"base_hp": 100,
				"weapon": Enums.WeaponType.FIRE_BALL,
				"guardian_of": Enums.MasterType.WARLOCK,
			}
		Enums.ForceType.AIR:
			return {
				"base_hp": 100,
				"weapon": Enums.WeaponType.C_PRESS,
				"guardian_of": Enums.MasterType.SORCERER,
			}
		Enums.ForceType.EARTH:
			return {
				"base_hp": 100,
				"weapon": Enums.WeaponType.HELLFIRE,
				"guardian_of": Enums.MasterType.WIZARD,
			}
		Enums.ForceType.WATER:
			return {
				"base_hp": 100,
				"weapon": Enums.WeaponType.FIRE_BALL,
				"guardian_of": Enums.MasterType.NECROMANCER,
			}
		_:
			return {}


## Check if a master can summon a specific force
## Summoner can summon all forces, other masters can only summon their guardian force
static func can_master_summon_force(master_type: Enums.MasterType, force_type: Enums.ForceType) -> bool:
	# Summoner can summon all forces
	if master_type == Enums.MasterType.SUMMONER:
		return true

	# Other masters can only summon their guardian force
	var force_config := get_force_config(force_type)
	if force_config.is_empty():
		return false

	return force_config.guardian_of == master_type


## Initialize force from configuration
func init_from_config(type: Enums.ForceType, kingdom: int) -> void:
	var config := get_force_config(type)

	force_type = type
	weapon = config.weapon
	max_hp = config.base_hp
	hp = max_hp
	owner_index = kingdom


## Reduce HP by damage amount. Cannot go below 0.
## IMPORTANT: Forces do NOT recover HP - damage is permanent until campaign map reset
func take_damage(amount: int) -> void:
	hp -= amount
	if hp < 0:
		hp = 0


## Returns true if force is alive (HP > 0)
func is_alive() -> bool:
	return hp > 0
