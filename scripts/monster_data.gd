class_name MonsterData

## Static monster definitions for all ~80 monsters in the game.
## Includes base stats, movement types, weapons, alignments, and evolution chains.
## Data source: docs/data-structures.md section 2


## Monster properties dictionary structure:
## {
##   "name": String,
##   "base_hp": int,
##   "mobility": int,
##   "movement_type": TerrainData.MovementType,
##   "weapon": Enums.WeaponType,
##   "alignment": Enums.Alignment,
##   "evolves_to": String (empty if final evolution)
## }


static var _monsters: Dictionary = {}


static func _static_init() -> void:
	_build_monsters()


## Returns monster data for the given monster name.
## Returns null if monster doesn't exist.
static func get_monster(monster_name: String) -> Dictionary:
	if _monsters.has(monster_name):
		return _monsters[monster_name]
	return {}


## Returns all monsters as a dictionary.
static func get_all_monsters() -> Dictionary:
	return _monsters.duplicate()


#region Private monster data builders

static func _build_monsters() -> void:
	_add_warlock_exclusive()
	_add_sorcerer_exclusive()
	_add_wizard_exclusive()
	_add_necromancer_exclusive()
	_add_summoner_exclusive()
	_add_shared_monsters()


## Warlock (Law) - Exclusive Monsters
static func _add_warlock_exclusive() -> void:
	# Dragon line (Fire)
	_monsters["Warlock Dragon"] = {
		"name": "Warlock Dragon",
		"base_hp": 40,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.FIERY_LAND,
		"weapon": Enums.WeaponType.FIRE_BALL,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Dragon Lord",
	}
	_monsters["Dragon Lord"] = {
		"name": "Dragon Lord",
		"base_hp": 51,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.FIERY_LAND,
		"weapon": Enums.WeaponType.F_PRESS,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Fire Dragon",
	}
	_monsters["Fire Dragon"] = {
		"name": "Fire Dragon",
		"base_hp": 78,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.FIERY_LAND,
		"weapon": Enums.WeaponType.F_PRESS,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}

	# Roamer line
	_monsters["Roamer"] = {
		"name": "Roamer",
		"base_hp": 33,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Carthage",
	}
	_monsters["Carthage"] = {
		"name": "Carthage",
		"base_hp": 44,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.SPEAR,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Caesar",
	}
	_monsters["Caesar"] = {
		"name": "Caesar",
		"base_hp": 62,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.SWORD,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}

	# Manticore line
	_monsters["Manticore"] = {
		"name": "Manticore",
		"base_hp": 40,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Sphynx",
	}
	_monsters["Sphynx"] = {
		"name": "Sphynx",
		"base_hp": 60,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.FIERY_SKY,
		"weapon": Enums.WeaponType.HELLFIRE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}


## Sorcerer (Law) - Exclusive Monsters
static func _add_sorcerer_exclusive() -> void:
	# Dragon line (Ice)
	_monsters["Sorcerer Dragon"] = {
		"name": "Sorcerer Dragon",
		"base_hp": 40,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.C_BALL,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Frost Dragon",
	}
	_monsters["Frost Dragon"] = {
		"name": "Frost Dragon",
		"base_hp": 51,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.C_PRESS,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Ice Dragon",
	}
	_monsters["Ice Dragon"] = {
		"name": "Ice Dragon",
		"base_hp": 88,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.C_PRESS,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}

	# Soldier line
	_monsters["Soldier"] = {
		"name": "Soldier",
		"base_hp": 34,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Fighter",
	}
	_monsters["Fighter"] = {
		"name": "Fighter",
		"base_hp": 46,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.SWORD,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Crusader",
	}
	_monsters["Crusader"] = {
		"name": "Crusader",
		"base_hp": 70,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.SKY,
		"weapon": Enums.WeaponType.SWORD,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}

	# Unicorn line
	_monsters["Unicorn"] = {
		"name": "Unicorn",
		"base_hp": 33,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.M_ARROW,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Tricorn",
	}
	_monsters["Tricorn"] = {
		"name": "Tricorn",
		"base_hp": 48,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}

	# Angel line
	_monsters["Angel"] = {
		"name": "Angel",
		"base_hp": 30,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.LIGHTNING,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Archangel",
	}
	_monsters["Archangel"] = {
		"name": "Archangel",
		"base_hp": 62,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.LIGHTNING,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Angel Knight",
	}
	_monsters["Angel Knight"] = {
		"name": "Angel Knight",
		"base_hp": 60,
		"mobility": 8,
		"movement_type": TerrainData.MovementType.SKY,
		"weapon": Enums.WeaponType.H_THUNDER,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}


## Wizard (Chaos) - Exclusive Monsters
static func _add_wizard_exclusive() -> void:
	# Dragon line (Air)
	_monsters["Wizard Dragon"] = {
		"name": "Wizard Dragon",
		"base_hp": 42,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.FIERY_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Sky Dragon",
	}
	_monsters["Sky Dragon"] = {
		"name": "Sky Dragon",
		"base_hp": 48,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.FIERY_SKY,
		"weapon": Enums.WeaponType.FIRE_BALL,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Air Dragon",
	}
	_monsters["Air Dragon"] = {
		"name": "Air Dragon",
		"base_hp": 96,
		"mobility": 8,
		"movement_type": TerrainData.MovementType.FIERY_LAND,
		"weapon": Enums.WeaponType.FIRE_BALL,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}

	# Barbarian line
	_monsters["Barbarian"] = {
		"name": "Barbarian",
		"base_hp": 34,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Berserker",
	}
	_monsters["Berserker"] = {
		"name": "Berserker",
		"base_hp": 48,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Mad Fighter",
	}
	_monsters["Mad Fighter"] = {
		"name": "Mad Fighter",
		"base_hp": 63,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.HELLFIRE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}

	# Griffon line
	_monsters["Griffon"] = {
		"name": "Griffon",
		"base_hp": 22,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Hippogriffon",
	}
	_monsters["Hippogriffon"] = {
		"name": "Hippogriffon",
		"base_hp": 24,
		"mobility": 8,
		"movement_type": TerrainData.MovementType.SKY,
		"weapon": Enums.WeaponType.FIRE_BALL,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}


## Necromancer (Chaos) - Exclusive Monsters
static func _add_necromancer_exclusive() -> void:
	# Dragon line (Death)
	_monsters["Necromancer Dragon"] = {
		"name": "Necromancer Dragon",
		"base_hp": 42,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Dark Dragon",
	}
	_monsters["Dark Dragon"] = {
		"name": "Dark Dragon",
		"base_hp": 72,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.C_PRESS,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Death Dragon",
	}
	_monsters["Death Dragon"] = {
		"name": "Death Dragon",
		"base_hp": 90,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.C_PRESS,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}

	# Minotaur line
	_monsters["Minotaur"] = {
		"name": "Minotaur",
		"base_hp": 38,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Gorgon",
	}
	_monsters["Gorgon"] = {
		"name": "Gorgon",
		"base_hp": 45,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.SMALL_LAND,
		"weapon": Enums.WeaponType.M_ARROW,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Sky Gorgon",
	}
	_monsters["Sky Gorgon"] = {
		"name": "Sky Gorgon",
		"base_hp": 55,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.M_STORM,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}


## Summoner (Neutral) - Exclusive Monsters
static func _add_summoner_exclusive() -> void:
	# Dragon lines
	_monsters["Summoner Dragon"] = {
		"name": "Summoner Dragon",
		"base_hp": 46,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.FIERY_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "Silver Dragon",
	}
	_monsters["Silver Dragon"] = {
		"name": "Silver Dragon",
		"base_hp": 70,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.FIERY_LAND,
		"weapon": Enums.WeaponType.C_PRESS,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "",
	}
	_monsters["Gold Dragon"] = {
		"name": "Gold Dragon",
		"base_hp": 70,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.F_PRESS,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "",
	}

	# Gorem line
	_monsters["Gorem"] = {
		"name": "Gorem",
		"base_hp": 30,
		"mobility": 4,
		"movement_type": TerrainData.MovementType.BIG_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "Stone Gorem",
	}
	_monsters["Stone Gorem"] = {
		"name": "Stone Gorem",
		"base_hp": 35,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.BIG_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "Iron Gorem",
	}
	_monsters["Iron Gorem"] = {
		"name": "Iron Gorem",
		"base_hp": 40,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.BIG_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "",
	}


## Shared monsters between multiple masters
static func _add_shared_monsters() -> void:
	# Warlock + Sorcerer (Law)
	_monsters["Troll"] = {
		"name": "Troll",
		"base_hp": 40,
		"mobility": 4,
		"movement_type": TerrainData.MovementType.BIG_LAND,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Giant",
	}
	_monsters["Giant"] = {
		"name": "Giant",
		"base_hp": 75,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.BIG_LAND,
		"weapon": Enums.WeaponType.SWORD,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Colossus",
	}
	_monsters["Colossus"] = {
		"name": "Colossus",
		"base_hp": 110,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_LAND,
		"weapon": Enums.WeaponType.FIST,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}
	_monsters["Rock"] = {
		"name": "Rock",
		"base_hp": 30,
		"mobility": 10,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}
	_monsters["Phoenix"] = {
		"name": "Phoenix",
		"base_hp": 24,
		"mobility": 9,
		"movement_type": TerrainData.MovementType.SKY,
		"weapon": Enums.WeaponType.FIRE_BALL,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}
	_monsters["Mermaid"] = {
		"name": "Mermaid",
		"base_hp": 26,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.SMALL_OCEAN,
		"weapon": Enums.WeaponType.M_BLAST,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Siren",
	}
	_monsters["Siren"] = {
		"name": "Siren",
		"base_hp": 45,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.SMALL_OCEAN,
		"weapon": Enums.WeaponType.M_ARROW,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}

	# Warlock + Sorcerer + Summoner (Law/Neutral)
	_monsters["Serpent"] = {
		"name": "Serpent",
		"base_hp": 73,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.BIG_OCEAN,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "",
	}
	_monsters["Sea Dragon"] = {
		"name": "Sea Dragon",
		"base_hp": 83,
		"mobility": 8,
		"movement_type": TerrainData.MovementType.BIG_OCEAN,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "",
	}

	# Wizard + Necromancer (Chaos)
	_monsters["Wraith"] = {
		"name": "Wraith",
		"base_hp": 12,
		"mobility": 3,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.DEATH_CRY,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Dark Wraith",
	}
	_monsters["Dark Wraith"] = {
		"name": "Dark Wraith",
		"base_hp": 24,
		"mobility": 4,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.DEATH_CRY,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Black Wraith",
	}
	_monsters["Black Wraith"] = {
		"name": "Black Wraith",
		"base_hp": 36,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.LOW_SKY,
		"weapon": Enums.WeaponType.DEATH_CRY,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}
	_monsters["Cyclops"] = {
		"name": "Cyclops",
		"base_hp": 46,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Mono Giant",
	}
	_monsters["Mono Giant"] = {
		"name": "Mono Giant",
		"base_hp": 66,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.ICE_SWORD,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Ice Giant",
	}
	_monsters["Ice Giant"] = {
		"name": "Ice Giant",
		"base_hp": 86,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_TUNDRA,
		"weapon": Enums.WeaponType.ICE_SWORD,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}
	_monsters["Kraken"] = {
		"name": "Kraken",
		"base_hp": 65,
		"mobility": 6,
		"movement_type": TerrainData.MovementType.BIG_OCEAN,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "Tentaclus",
	}
	_monsters["Tentaclus"] = {
		"name": "Tentaclus",
		"base_hp": 75,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.BIG_OCEAN,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.CHAOS,
		"evolves_to": "",
	}

	# Wizard + Necromancer + Sorcerer (Mixed -> Law since Sorcerer is Law)
	_monsters["Pegasus"] = {
		"name": "Pegasus",
		"base_hp": 30,
		"mobility": 7,
		"movement_type": TerrainData.MovementType.SKY,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "Mono Pegasus",
	}
	_monsters["Mono Pegasus"] = {
		"name": "Mono Pegasus",
		"base_hp": 42,
		"mobility": 9,
		"movement_type": TerrainData.MovementType.HIGH_SKY,
		"weapon": Enums.WeaponType.NONE,
		"alignment": Enums.Alignment.LAW,
		"evolves_to": "",
	}

	# Necromancer + Summoner (Chaos/Neutral -> Neutral)
	_monsters["Lizard Man"] = {
		"name": "Lizard Man",
		"base_hp": 30,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.DUNE,
		"weapon": Enums.WeaponType.SWORD_F,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "Twin Head",
	}
	_monsters["Twin Head"] = {
		"name": "Twin Head",
		"base_hp": 48,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.DUNE,
		"weapon": Enums.WeaponType.FIRE_BALL,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "Hydra",
	}
	_monsters["Hydra"] = {
		"name": "Hydra",
		"base_hp": 60,
		"mobility": 5,
		"movement_type": TerrainData.MovementType.DUNE,
		"weapon": Enums.WeaponType.FIRE_BALL,
		"alignment": Enums.Alignment.NEUTRAL,
		"evolves_to": "",
	}

#endregion
