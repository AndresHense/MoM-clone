class_name SpellData

## Static spell definitions for all 19 magic spells (9 basic + 10 special).
## Basic spells available to all masters, special spells unique to each master.
## Data source: docs/data-structures.md section 7


## Spell properties dictionary structure:
## {
##   "name": String,
##   "mp_cost": int,
##   "target_type": String (single_ally, single_enemy, all_allies, area, global, any_single),
##   "is_special": bool,
##   "master_type": Enums.MasterType (only for special spells),
##   "description": String
## }


static var _spells: Dictionary = {}


static func _static_init() -> void:
	_build_spells()


## Returns spell data for the given spell name.
## Returns empty dictionary if spell doesn't exist.
static func get_spell(spell_name: String) -> Dictionary:
	if _spells.has(spell_name):
		return _spells[spell_name]
	return {}


## Returns all spells as a dictionary.
static func get_all_spells() -> Dictionary:
	return _spells.duplicate()


## Returns only basic spells (available to all masters).
static func get_basic_spells() -> Array[Dictionary]:
	var basic: Array[Dictionary] = []
	for spell_name in _spells:
		var spell: Dictionary = _spells[spell_name]
		if not spell.is_special:
			basic.append(spell)
	return basic


## Returns only special spells (master-specific).
static func get_special_spells() -> Array[Dictionary]:
	var special: Array[Dictionary] = []
	for spell_name in _spells:
		var spell: Dictionary = _spells[spell_name]
		if spell.is_special:
			special.append(spell)
	return special


## Returns special spells for a specific master type.
static func get_spells_for_master(master_type: Enums.MasterType) -> Array[Dictionary]:
	var master_spells: Array[Dictionary] = []
	for spell_name in _spells:
		var spell: Dictionary = _spells[spell_name]
		if spell.is_special and spell.has("master_type") and spell.master_type == master_type:
			master_spells.append(spell)
	return master_spells


#region Private spell data builders

static func _build_spells() -> void:
	_add_basic_spells()
	_add_warlock_spells()
	_add_sorcerer_spells()
	_add_wizard_spells()
	_add_necromancer_spells()
	_add_summoner_spells()


## Basic spells (available to all masters)
static func _add_basic_spells() -> void:
	_spells["Heal"] = {
		"name": "Heal",
		"mp_cost": 10,
		"target_type": "single_ally",
		"is_special": false,
		"description": "Restore HP to one ally monster",
	}

	_spells["Heal All"] = {
		"name": "Heal All",
		"mp_cost": 40,
		"target_type": "all_allies",
		"is_special": false,
		"description": "Restore HP to all ally monsters map-wide",
	}

	_spells["Sleep"] = {
		"name": "Sleep",
		"mp_cost": 20,
		"target_type": "single_enemy",
		"is_special": false,
		"description": "Put enemy monster to sleep for 1 turn",
	}

	_spells["Awaken"] = {
		"name": "Awaken",
		"mp_cost": 30,
		"target_type": "single_ally",
		"is_special": false,
		"description": "Wake up sleeping ally monster",
	}

	_spells["Warp"] = {
		"name": "Warp",
		"mp_cost": 30,
		"target_type": "single_ally",
		"is_special": false,
		"description": "Teleport ally monster between owned towers",
	}

	_spells["Again"] = {
		"name": "Again",
		"mp_cost": 30,
		"target_type": "single_ally",
		"is_special": false,
		"description": "Reactivate ally monster that has already acted",
	}

	_spells["Meteor"] = {
		"name": "Meteor",
		"mp_cost": 60,
		"target_type": "area",
		"is_special": false,
		"description": "Damage all monsters in hexes around master",
	}

	_spells["Stream"] = {
		"name": "Stream",
		"mp_cost": 80,
		"target_type": "area",
		"is_special": false,
		"description": "Damage monsters adjacent to target hex",
	}

	_spells["Mind"] = {
		"name": "Mind",
		"mp_cost": 30,
		"target_type": "any_single",
		"is_special": false,
		"description": "Damage any single monster's HP",
	}


## Warlock special spells
static func _add_warlock_spells() -> void:
	_spells["Shield"] = {
		"name": "Shield",
		"mp_cost": 20,
		"target_type": "single_ally",
		"is_special": true,
		"master_type": Enums.MasterType.WARLOCK,
		"description": "Increase defense for one ally monster",
	}

	_spells["Storm"] = {
		"name": "Storm",
		"mp_cost": 30,
		"target_type": "area",
		"is_special": true,
		"master_type": Enums.MasterType.WARLOCK,
		"description": "Teleport monster 10 hexes away randomly",
	}


## Sorcerer special spells
static func _add_sorcerer_spells() -> void:
	_spells["Quick"] = {
		"name": "Quick",
		"mp_cost": 20,
		"target_type": "single_ally",
		"is_special": true,
		"master_type": Enums.MasterType.SORCERER,
		"description": "Increase attack number by 1 for ally",
	}

	_spells["Refresh"] = {
		"name": "Refresh",
		"mp_cost": 40,
		"target_type": "single_ally",
		"is_special": true,
		"master_type": Enums.MasterType.SORCERER,
		"description": "Fully recover one ally monster's HP",
	}


## Wizard special spells
static func _add_wizard_spells() -> void:
	_spells["Stone"] = {
		"name": "Stone",
		"mp_cost": 30,
		"target_type": "single_enemy",
		"is_special": true,
		"master_type": Enums.MasterType.WIZARD,
		"description": "Immobilize enemy monster for current turn",
	}

	_spells["Fast"] = {
		"name": "Fast",
		"mp_cost": 50,
		"target_type": "single_ally",
		"is_special": true,
		"master_type": Enums.MasterType.WIZARD,
		"description": "Increase mobility for ally monster",
	}


## Necromancer special spells
static func _add_necromancer_spells() -> void:
	_spells["Reverse"] = {
		"name": "Reverse",
		"mp_cost": 40,
		"target_type": "global",
		"is_special": true,
		"master_type": Enums.MasterType.NECROMANCER,
		"description": "Reverse time of day flow direction",
	}

	_spells["Confuse"] = {
		"name": "Confuse",
		"mp_cost": 70,
		"target_type": "single_enemy",
		"is_special": true,
		"master_type": Enums.MasterType.NECROMANCER,
		"description": "Take control of enemy level 1 monster",
	}


## Summoner special spells
static func _add_summoner_spells() -> void:
	_spells["Sonic Boom"] = {
		"name": "Sonic Boom",
		"mp_cost": 30,
		"target_type": "global",
		"is_special": true,
		"master_type": Enums.MasterType.SUMMONER,
		"description": "Deal 5 HP damage max to all monsters not in buildings",
	}

	_spells["Tower Heal"] = {
		"name": "Tower Heal",
		"mp_cost": 40,
		"target_type": "all_allies",
		"is_special": true,
		"master_type": Enums.MasterType.SUMMONER,
		"description": "Heal 10-20 HP to all allies in towers",
	}

#endregion
