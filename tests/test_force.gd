extends GutTest

## Tests for Force: elemental guardians (Fire, Air, Earth, Water) with fixed HP and weapons.


# T2.7 — Force class existence

func test_force_class_exists() -> void:
	var force := Force.new()
	assert_not_null(force, "Force class should exist")


# T2.7 — Force configurations

func test_fire_force_configuration() -> void:
	var config: Dictionary = Force.get_force_config(Enums.ForceType.FIRE)

	assert_eq(config.base_hp, 100, "Fire force should have 100 HP")
	assert_eq(config.weapon, Enums.WeaponType.FIRE_BALL, "Fire force should have Fire Ball weapon")
	assert_eq(config.guardian_of, Enums.MasterType.WARLOCK, "Fire force is guardian of Warlock")


func test_air_force_configuration() -> void:
	var config: Dictionary = Force.get_force_config(Enums.ForceType.AIR)

	assert_eq(config.base_hp, 100, "Air force should have 100 HP")
	assert_eq(config.weapon, Enums.WeaponType.C_PRESS, "Air force should have C Press weapon")
	assert_eq(config.guardian_of, Enums.MasterType.SORCERER, "Air force is guardian of Sorcerer")


func test_earth_force_configuration() -> void:
	var config: Dictionary = Force.get_force_config(Enums.ForceType.EARTH)

	assert_eq(config.base_hp, 100, "Earth force should have 100 HP")
	assert_eq(config.weapon, Enums.WeaponType.HELLFIRE, "Earth force should have Hellfire weapon")
	assert_eq(config.guardian_of, Enums.MasterType.WIZARD, "Earth force is guardian of Wizard")


func test_water_force_configuration() -> void:
	var config: Dictionary = Force.get_force_config(Enums.ForceType.WATER)

	assert_eq(config.base_hp, 100, "Water force should have 100 HP")
	assert_eq(config.weapon, Enums.WeaponType.FIRE_BALL, "Water force should have Fire Ball weapon")
	assert_eq(config.guardian_of, Enums.MasterType.NECROMANCER, "Water force is guardian of Necromancer")


# T2.7 — Force summoning permissions

func test_warlock_can_summon_fire() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.WARLOCK, Enums.ForceType.FIRE)
	assert_true(can_summon, "Warlock should be able to summon Fire")


func test_warlock_cannot_summon_air() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.WARLOCK, Enums.ForceType.AIR)
	assert_false(can_summon, "Warlock should NOT be able to summon Air")


func test_sorcerer_can_summon_air() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.SORCERER, Enums.ForceType.AIR)
	assert_true(can_summon, "Sorcerer should be able to summon Air")


func test_sorcerer_cannot_summon_earth() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.SORCERER, Enums.ForceType.EARTH)
	assert_false(can_summon, "Sorcerer should NOT be able to summon Earth")


func test_wizard_can_summon_earth() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.WIZARD, Enums.ForceType.EARTH)
	assert_true(can_summon, "Wizard should be able to summon Earth")


func test_wizard_cannot_summon_fire() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.WIZARD, Enums.ForceType.FIRE)
	assert_false(can_summon, "Wizard should NOT be able to summon Fire")


func test_necromancer_can_summon_water() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.NECROMANCER, Enums.ForceType.WATER)
	assert_true(can_summon, "Necromancer should be able to summon Water")


func test_necromancer_cannot_summon_air() -> void:
	var can_summon: bool = Force.can_master_summon_force(Enums.MasterType.NECROMANCER, Enums.ForceType.AIR)
	assert_false(can_summon, "Necromancer should NOT be able to summon Air")


func test_summoner_can_summon_all_forces() -> void:
	assert_true(Force.can_master_summon_force(Enums.MasterType.SUMMONER, Enums.ForceType.FIRE), "Summoner should summon Fire")
	assert_true(Force.can_master_summon_force(Enums.MasterType.SUMMONER, Enums.ForceType.AIR), "Summoner should summon Air")
	assert_true(Force.can_master_summon_force(Enums.MasterType.SUMMONER, Enums.ForceType.EARTH), "Summoner should summon Earth")
	assert_true(Force.can_master_summon_force(Enums.MasterType.SUMMONER, Enums.ForceType.WATER), "Summoner should summon Water")


# T2.7 — Force instance creation

func test_create_fire_force() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.FIRE, 0)

	assert_eq(force.force_type, Enums.ForceType.FIRE, "Force type should be FIRE")
	assert_eq(force.hp, 100, "Fire force should start with 100 HP")
	assert_eq(force.max_hp, 100, "Fire force max HP should be 100")
	assert_eq(force.weapon, Enums.WeaponType.FIRE_BALL, "Fire force should have Fire Ball weapon")
	assert_eq(force.owner_index, 0, "Owner should be kingdom 0")


func test_create_air_force() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.AIR, 1)

	assert_eq(force.force_type, Enums.ForceType.AIR, "Force type should be AIR")
	assert_eq(force.hp, 100, "Air force should start with 100 HP")
	assert_eq(force.weapon, Enums.WeaponType.C_PRESS, "Air force should have C Press weapon")
	assert_eq(force.owner_index, 1, "Owner should be kingdom 1")


func test_create_earth_force() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.EARTH, 2)

	assert_eq(force.force_type, Enums.ForceType.EARTH, "Force type should be EARTH")
	assert_eq(force.hp, 100, "Earth force should start with 100 HP")
	assert_eq(force.weapon, Enums.WeaponType.HELLFIRE, "Earth force should have Hellfire weapon")
	assert_eq(force.owner_index, 2, "Owner should be kingdom 2")


func test_create_water_force() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.WATER, 3)

	assert_eq(force.force_type, Enums.ForceType.WATER, "Force type should be WATER")
	assert_eq(force.hp, 100, "Water force should start with 100 HP")
	assert_eq(force.weapon, Enums.WeaponType.FIRE_BALL, "Water force should have Fire Ball weapon")
	assert_eq(force.owner_index, 3, "Owner should be kingdom 3")


# T2.7 — Force HP management (does not recover)

func test_force_takes_damage() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.FIRE, 0)

	force.take_damage(30)
	assert_eq(force.hp, 70, "HP should be reduced to 70 after 30 damage")


func test_force_hp_cannot_go_below_zero() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.FIRE, 0)

	force.take_damage(150)
	assert_eq(force.hp, 0, "HP cannot go below 0")


func test_force_is_alive() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.FIRE, 0)

	assert_true(force.is_alive(), "Force with HP > 0 should be alive")

	force.take_damage(100)
	assert_false(force.is_alive(), "Force with HP = 0 should be dead")


# T2.7 — Force does NOT recover HP (key mechanic)

func test_force_cannot_heal() -> void:
	var force := Force.new()
	force.init_from_config(Enums.ForceType.FIRE, 0)

	force.take_damage(50)
	assert_eq(force.hp, 50, "HP should be 50 after damage")

	# Forces do not have a heal() method - HP loss is permanent
	# This is a key game mechanic: forces don't recover HP
	assert_eq(force.hp, 50, "Force HP should remain at 50 (no recovery)")
