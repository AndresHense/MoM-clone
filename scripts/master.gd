class_name Master
extends RefCounted

## Master data and instance with MP, position, special magic, and available monsters.
## Each of the 5 master types has unique alignment, guardian force, and spell roster.


# Instance properties
var master_type: Enums.MasterType
var alignment: Enums.Alignment
var guardian_force: Enums.ForceType
var current_mp: int = 0
var max_mp: int = 100
var position: Vector2i = Vector2i.ZERO
var is_player_controlled: bool = false
var has_acted_this_turn: bool = false
var owner_index: int = 0  # Kingdom 0-3 (Blue, Red, Green, Yellow)
var available_monster_names: Array[String] = []
var special_magic: Array[Dictionary] = []  # [{name: String, mp_cost: int}]


## Static function to get master configuration
## Returns a dictionary with alignment, guardian_force, special_magic, and available_monster_names
static func get_master_config(type: Enums.MasterType) -> Dictionary:
	match type:
		Enums.MasterType.WARLOCK:
			return {
				"alignment": Enums.Alignment.LAW,
				"guardian_force": Enums.ForceType.FIRE,
				"special_magic": [
					{"name": "Shield", "mp_cost": 20},
					{"name": "Storm", "mp_cost": 30},
				],
				"available_monster_names": _get_warlock_monsters(),
			}
		Enums.MasterType.SORCERER:
			return {
				"alignment": Enums.Alignment.LAW,
				"guardian_force": Enums.ForceType.AIR,
				"special_magic": [
					{"name": "Quick", "mp_cost": 20},
					{"name": "Refresh", "mp_cost": 40},
				],
				"available_monster_names": _get_sorcerer_monsters(),
			}
		Enums.MasterType.WIZARD:
			return {
				"alignment": Enums.Alignment.CHAOS,
				"guardian_force": Enums.ForceType.EARTH,
				"special_magic": [
					{"name": "Stone", "mp_cost": 30},
					{"name": "Fast", "mp_cost": 50},
				],
				"available_monster_names": _get_wizard_monsters(),
			}
		Enums.MasterType.NECROMANCER:
			return {
				"alignment": Enums.Alignment.CHAOS,
				"guardian_force": Enums.ForceType.WATER,
				"special_magic": [
					{"name": "Reverse", "mp_cost": 40},
					{"name": "Confuse", "mp_cost": 70},
				],
				"available_monster_names": _get_necromancer_monsters(),
			}
		Enums.MasterType.SUMMONER:
			return {
				"alignment": Enums.Alignment.NEUTRAL,
				"guardian_force": Enums.ForceType.FIRE,  # Summoner can summon all forces
				"special_magic": [
					{"name": "Sonic Boom", "mp_cost": 30},
					{"name": "Tower Heal", "mp_cost": 40},
				],
				"available_monster_names": _get_summoner_monsters(),
			}
		_:
			return {}


## Initialize master from configuration
func init_from_config(
	type: Enums.MasterType,
	start_position: Vector2i,
	kingdom: int,
	player_controlled: bool,
	mp: int
) -> void:
	var config := get_master_config(type)

	master_type = type
	alignment = config.alignment
	guardian_force = config.guardian_force
	position = start_position
	owner_index = kingdom
	is_player_controlled = player_controlled
	max_mp = mp
	current_mp = mp
	has_acted_this_turn = false

	# Properly duplicate arrays with correct types
	available_monster_names.clear()
	available_monster_names.append_array(config.available_monster_names)

	special_magic.clear()
	for spell: Dictionary in config.special_magic:
		special_magic.append(spell.duplicate())


#region Private monster list builders

static func _get_warlock_monsters() -> Array[String]:
	var monsters: Array[String] = []

	# Warlock exclusives
	monsters.append_array([
		"Warlock Dragon",
		"Roamer",
		"Manticore",
	])

	# Warlock + Sorcerer shared
	monsters.append_array([
		"Troll",
		"Rock",
		"Phoenix",
		"Mermaid",
	])

	# Warlock + Sorcerer + Summoner shared
	monsters.append_array([
		"Serpent",
		"Sea Dragon",
	])

	return monsters


static func _get_sorcerer_monsters() -> Array[String]:
	var monsters: Array[String] = []

	# Sorcerer exclusives
	monsters.append_array([
		"Sorcerer Dragon",
		"Soldier",
		"Unicorn",
		"Angel",
	])

	# Warlock + Sorcerer shared
	monsters.append_array([
		"Troll",
		"Rock",
		"Phoenix",
		"Mermaid",
	])

	# Warlock + Sorcerer + Summoner shared
	monsters.append_array([
		"Serpent",
		"Sea Dragon",
	])

	# Wizard + Necromancer + Sorcerer shared
	monsters.append_array([
		"Pegasus",
	])

	return monsters


static func _get_wizard_monsters() -> Array[String]:
	var monsters: Array[String] = []

	# Wizard exclusives
	monsters.append_array([
		"Wizard Dragon",
		"Barbarian",
		"Griffon",
	])

	# Wizard + Necromancer shared
	monsters.append_array([
		"Wraith",
		"Cyclops",
		"Kraken",
	])

	# Wizard + Necromancer + Sorcerer shared
	monsters.append_array([
		"Pegasus",
	])

	return monsters


static func _get_necromancer_monsters() -> Array[String]:
	var monsters: Array[String] = []

	# Necromancer exclusives
	monsters.append_array([
		"Necromancer Dragon",
		"Minotaur",
	])

	# Wizard + Necromancer shared
	monsters.append_array([
		"Wraith",
		"Cyclops",
		"Kraken",
	])

	# Wizard + Necromancer + Sorcerer shared
	monsters.append_array([
		"Pegasus",
	])

	# Necromancer + Summoner shared
	monsters.append_array([
		"Lizard Man",
	])

	return monsters


static func _get_summoner_monsters() -> Array[String]:
	var monsters: Array[String] = []

	# Summoner exclusives
	monsters.append_array([
		"Summoner Dragon",
		"Gold Dragon",
		"Gorem",
	])

	# Warlock + Sorcerer + Summoner shared
	monsters.append_array([
		"Serpent",
		"Sea Dragon",
	])

	# Necromancer + Summoner shared
	monsters.append_array([
		"Lizard Man",
	])

	return monsters

#endregion
