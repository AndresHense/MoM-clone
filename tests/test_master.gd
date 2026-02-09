extends GutTest

## Tests for Master: master data and instances with MP, position, special magic,
## and available monsters.


# T2.4 — Master class existence

func test_master_class_exists() -> void:
	var master := Master.new()
	assert_not_null(master, "Master class should exist")


# T2.4 — Master type configurations

func test_warlock_configuration() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.WARLOCK)

	assert_eq(config.alignment, Enums.Alignment.LAW, "Warlock should be Law")
	assert_eq(config.guardian_force, Enums.ForceType.FIRE, "Warlock's guardian should be Fire")
	assert_eq(config.special_magic.size(), 2, "Warlock should have 2 special spells")

	# Check special magic
	assert_has(config.special_magic, {"name": "Shield", "mp_cost": 20}, "Warlock should have Shield")
	assert_has(config.special_magic, {"name": "Storm", "mp_cost": 30}, "Warlock should have Storm")


func test_sorcerer_configuration() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.SORCERER)

	assert_eq(config.alignment, Enums.Alignment.LAW, "Sorcerer should be Law")
	assert_eq(config.guardian_force, Enums.ForceType.AIR, "Sorcerer's guardian should be Air")
	assert_eq(config.special_magic.size(), 2, "Sorcerer should have 2 special spells")

	# Check special magic
	assert_has(config.special_magic, {"name": "Quick", "mp_cost": 20}, "Sorcerer should have Quick")
	assert_has(config.special_magic, {"name": "Refresh", "mp_cost": 40}, "Sorcerer should have Refresh")


func test_wizard_configuration() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.WIZARD)

	assert_eq(config.alignment, Enums.Alignment.CHAOS, "Wizard should be Chaos")
	assert_eq(config.guardian_force, Enums.ForceType.EARTH, "Wizard's guardian should be Earth")
	assert_eq(config.special_magic.size(), 2, "Wizard should have 2 special spells")

	# Check special magic
	assert_has(config.special_magic, {"name": "Stone", "mp_cost": 30}, "Wizard should have Stone")
	assert_has(config.special_magic, {"name": "Fast", "mp_cost": 50}, "Wizard should have Fast")


func test_necromancer_configuration() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.NECROMANCER)

	assert_eq(config.alignment, Enums.Alignment.CHAOS, "Necromancer should be Chaos")
	assert_eq(config.guardian_force, Enums.ForceType.WATER, "Necromancer's guardian should be Water")
	assert_eq(config.special_magic.size(), 2, "Necromancer should have 2 special spells")

	# Check special magic
	assert_has(config.special_magic, {"name": "Reverse", "mp_cost": 40}, "Necromancer should have Reverse")
	assert_has(config.special_magic, {"name": "Confuse", "mp_cost": 70}, "Necromancer should have Confuse")


func test_summoner_configuration() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.SUMMONER)

	assert_eq(config.alignment, Enums.Alignment.NEUTRAL, "Summoner should be Neutral")
	# Summoner has all four forces - we'll check this differently
	assert_eq(config.special_magic.size(), 2, "Summoner should have 2 special spells")

	# Check special magic
	assert_has(config.special_magic, {"name": "Sonic Boom", "mp_cost": 30}, "Summoner should have Sonic Boom")
	assert_has(config.special_magic, {"name": "Tower Heal", "mp_cost": 40}, "Summoner should have Tower Heal")


# T2.4 — Master available monsters

func test_warlock_available_monsters() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.WARLOCK)
	var monsters: Array = config.available_monster_names

	# Exclusive Warlock monsters
	assert_has(monsters, "Warlock Dragon", "Warlock should have Warlock Dragon")
	assert_has(monsters, "Roamer", "Warlock should have Roamer")
	assert_has(monsters, "Manticore", "Warlock should have Manticore")

	# Shared monsters (Warlock + Sorcerer)
	assert_has(monsters, "Troll", "Warlock should have Troll")
	assert_has(monsters, "Rock", "Warlock should have Rock")
	assert_has(monsters, "Phoenix", "Warlock should have Phoenix")
	assert_has(monsters, "Mermaid", "Warlock should have Mermaid")

	# Shared monsters (Warlock + Sorcerer + Summoner)
	assert_has(monsters, "Serpent", "Warlock should have Serpent")
	assert_has(monsters, "Sea Dragon", "Warlock should have Sea Dragon")

	# Should NOT have other masters' exclusives
	assert_does_not_have(monsters, "Barbarian", "Warlock should NOT have Barbarian (Wizard exclusive)")
	assert_does_not_have(monsters, "Wraith", "Warlock should NOT have Wraith (Wizard/Necromancer shared)")


func test_sorcerer_available_monsters() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.SORCERER)
	var monsters: Array = config.available_monster_names

	# Exclusive Sorcerer monsters
	assert_has(monsters, "Sorcerer Dragon", "Sorcerer should have Sorcerer Dragon")
	assert_has(monsters, "Soldier", "Sorcerer should have Soldier")
	assert_has(monsters, "Unicorn", "Sorcerer should have Unicorn")
	assert_has(monsters, "Angel", "Sorcerer should have Angel")

	# Shared monsters (Warlock + Sorcerer)
	assert_has(monsters, "Troll", "Sorcerer should have Troll")
	assert_has(monsters, "Phoenix", "Sorcerer should have Phoenix")

	# Shared monsters (Wizard + Necromancer + Sorcerer)
	assert_has(monsters, "Pegasus", "Sorcerer should have Pegasus")


func test_wizard_available_monsters() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.WIZARD)
	var monsters: Array = config.available_monster_names

	# Exclusive Wizard monsters
	assert_has(monsters, "Wizard Dragon", "Wizard should have Wizard Dragon")
	assert_has(monsters, "Barbarian", "Wizard should have Barbarian")
	assert_has(monsters, "Griffon", "Wizard should have Griffon")

	# Shared monsters (Wizard + Necromancer)
	assert_has(monsters, "Wraith", "Wizard should have Wraith")
	assert_has(monsters, "Cyclops", "Wizard should have Cyclops")
	assert_has(monsters, "Kraken", "Wizard should have Kraken")

	# Shared monsters (Wizard + Necromancer + Sorcerer)
	assert_has(monsters, "Pegasus", "Wizard should have Pegasus")


func test_necromancer_available_monsters() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.NECROMANCER)
	var monsters: Array = config.available_monster_names

	# Exclusive Necromancer monsters
	assert_has(monsters, "Necromancer Dragon", "Necromancer should have Necromancer Dragon")
	assert_has(monsters, "Minotaur", "Necromancer should have Minotaur")

	# Shared monsters (Wizard + Necromancer)
	assert_has(monsters, "Wraith", "Necromancer should have Wraith")
	assert_has(monsters, "Cyclops", "Necromancer should have Cyclops")
	assert_has(monsters, "Kraken", "Necromancer should have Kraken")

	# Shared monsters (Necromancer + Summoner)
	assert_has(monsters, "Lizard Man", "Necromancer should have Lizard Man")

	# Shared monsters (Wizard + Necromancer + Sorcerer)
	assert_has(monsters, "Pegasus", "Necromancer should have Pegasus")

	# Should NOT have Warlock exclusives or Warlock+Sorcerer shared
	assert_does_not_have(monsters, "Roamer", "Necromancer should NOT have Roamer")
	assert_does_not_have(monsters, "Troll", "Necromancer should NOT have Troll (Warlock+Sorcerer shared)")


func test_summoner_available_monsters() -> void:
	var config: Dictionary = Master.get_master_config(Enums.MasterType.SUMMONER)
	var monsters: Array = config.available_monster_names

	# Exclusive Summoner monsters
	assert_has(monsters, "Summoner Dragon", "Summoner should have Summoner Dragon")
	assert_has(monsters, "Gold Dragon", "Summoner should have Gold Dragon")
	assert_has(monsters, "Gorem", "Summoner should have Gorem")

	# Shared monsters (Warlock + Sorcerer + Summoner)
	assert_has(monsters, "Serpent", "Summoner should have Serpent")
	assert_has(monsters, "Sea Dragon", "Summoner should have Sea Dragon")

	# Shared monsters (Necromancer + Summoner)
	assert_has(monsters, "Lizard Man", "Summoner should have Lizard Man")


# T2.4 — Master instance creation

func test_create_master_instance() -> void:
	var master := Master.new()
	master.init_from_config(Enums.MasterType.WARLOCK, Vector2i(10, 10), 0, true, 50)

	assert_eq(master.master_type, Enums.MasterType.WARLOCK, "Master type should be Warlock")
	assert_eq(master.alignment, Enums.Alignment.LAW, "Alignment should be Law")
	assert_eq(master.guardian_force, Enums.ForceType.FIRE, "Guardian force should be Fire")
	assert_eq(master.position, Vector2i(10, 10), "Position should be set correctly")
	assert_eq(master.owner_index, 0, "Owner index should be kingdom 0")
	assert_true(master.is_player_controlled, "Should be player controlled")
	assert_eq(master.max_mp, 50, "Max MP should be 50")
	assert_eq(master.current_mp, 50, "Current MP should start at max")


func test_master_defaults() -> void:
	var master := Master.new()
	master.init_from_config(Enums.MasterType.WIZARD, Vector2i(5, 5), 2, false, 80)

	assert_false(master.has_acted_this_turn, "has_acted_this_turn should start false")
	assert_not_null(master.available_monster_names, "available_monster_names should be set")
	assert_not_null(master.special_magic, "special_magic should be set")
