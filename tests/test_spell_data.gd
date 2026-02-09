extends GutTest

## Tests for SpellData: all 19 magic spells (9 basic + 10 special) with costs and effects.


# T3.1 — SpellData class existence

func test_spell_data_class_exists() -> void:
	var spell := SpellData.get_spell("Heal")
	assert_not_null(spell, "SpellData should return spell data")


# T3.1 — Basic spells (available to all masters)

func test_heal_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Heal")

	assert_eq(spell.name, "Heal", "Spell name should be Heal")
	assert_eq(spell.mp_cost, 10, "Heal should cost 10 MP")
	assert_eq(spell.target_type, "single_ally", "Heal should target single_ally")
	assert_false(spell.is_special, "Heal should be a basic spell")


func test_heal_all_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Heal All")

	assert_eq(spell.name, "Heal All", "Spell name should be Heal All")
	assert_eq(spell.mp_cost, 40, "Heal All should cost 40 MP")
	assert_eq(spell.target_type, "all_allies", "Heal All should target all_allies")
	assert_false(spell.is_special, "Heal All should be a basic spell")


func test_sleep_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Sleep")

	assert_eq(spell.name, "Sleep", "Spell name should be Sleep")
	assert_eq(spell.mp_cost, 20, "Sleep should cost 20 MP")
	assert_eq(spell.target_type, "single_enemy", "Sleep should target single_enemy")
	assert_false(spell.is_special, "Sleep should be a basic spell")


func test_awaken_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Awaken")

	assert_eq(spell.name, "Awaken", "Spell name should be Awaken")
	assert_eq(spell.mp_cost, 30, "Awaken should cost 30 MP")
	assert_eq(spell.target_type, "single_ally", "Awaken should target single_ally")
	assert_false(spell.is_special, "Awaken should be a basic spell")


func test_warp_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Warp")

	assert_eq(spell.name, "Warp", "Spell name should be Warp")
	assert_eq(spell.mp_cost, 30, "Warp should cost 30 MP")
	assert_eq(spell.target_type, "single_ally", "Warp should target single_ally")
	assert_false(spell.is_special, "Warp should be a basic spell")


func test_again_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Again")

	assert_eq(spell.name, "Again", "Spell name should be Again")
	assert_eq(spell.mp_cost, 30, "Again should cost 30 MP")
	assert_eq(spell.target_type, "single_ally", "Again should target single_ally")
	assert_false(spell.is_special, "Again should be a basic spell")


func test_meteor_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Meteor")

	assert_eq(spell.name, "Meteor", "Spell name should be Meteor")
	assert_eq(spell.mp_cost, 60, "Meteor should cost 60 MP")
	assert_eq(spell.target_type, "area", "Meteor should target area")
	assert_false(spell.is_special, "Meteor should be a basic spell")


func test_stream_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Stream")

	assert_eq(spell.name, "Stream", "Spell name should be Stream")
	assert_eq(spell.mp_cost, 80, "Stream should cost 80 MP")
	assert_eq(spell.target_type, "area", "Stream should target area")
	assert_false(spell.is_special, "Stream should be a basic spell")


func test_mind_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Mind")

	assert_eq(spell.name, "Mind", "Spell name should be Mind")
	assert_eq(spell.mp_cost, 30, "Mind should cost 30 MP")
	assert_eq(spell.target_type, "any_single", "Mind should target any_single")
	assert_false(spell.is_special, "Mind should be a basic spell")


# T3.1 — Warlock special spells

func test_shield_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Shield")

	assert_eq(spell.name, "Shield", "Spell name should be Shield")
	assert_eq(spell.mp_cost, 20, "Shield should cost 20 MP")
	assert_eq(spell.target_type, "single_ally", "Shield should target single_ally")
	assert_true(spell.is_special, "Shield should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.WARLOCK, "Shield belongs to Warlock")


func test_storm_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Storm")

	assert_eq(spell.name, "Storm", "Spell name should be Storm")
	assert_eq(spell.mp_cost, 30, "Storm should cost 30 MP")
	assert_eq(spell.target_type, "area", "Storm should target area")
	assert_true(spell.is_special, "Storm should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.WARLOCK, "Storm belongs to Warlock")


# T3.1 — Sorcerer special spells

func test_quick_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Quick")

	assert_eq(spell.name, "Quick", "Spell name should be Quick")
	assert_eq(spell.mp_cost, 20, "Quick should cost 20 MP")
	assert_eq(spell.target_type, "single_ally", "Quick should target single_ally")
	assert_true(spell.is_special, "Quick should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.SORCERER, "Quick belongs to Sorcerer")


func test_refresh_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Refresh")

	assert_eq(spell.name, "Refresh", "Spell name should be Refresh")
	assert_eq(spell.mp_cost, 40, "Refresh should cost 40 MP")
	assert_eq(spell.target_type, "single_ally", "Refresh should target single_ally")
	assert_true(spell.is_special, "Refresh should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.SORCERER, "Refresh belongs to Sorcerer")


# T3.1 — Wizard special spells

func test_stone_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Stone")

	assert_eq(spell.name, "Stone", "Spell name should be Stone")
	assert_eq(spell.mp_cost, 30, "Stone should cost 30 MP")
	assert_eq(spell.target_type, "single_enemy", "Stone should target single_enemy")
	assert_true(spell.is_special, "Stone should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.WIZARD, "Stone belongs to Wizard")


func test_fast_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Fast")

	assert_eq(spell.name, "Fast", "Spell name should be Fast")
	assert_eq(spell.mp_cost, 50, "Fast should cost 50 MP")
	assert_eq(spell.target_type, "single_ally", "Fast should target single_ally")
	assert_true(spell.is_special, "Fast should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.WIZARD, "Fast belongs to Wizard")


# T3.1 — Necromancer special spells

func test_reverse_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Reverse")

	assert_eq(spell.name, "Reverse", "Spell name should be Reverse")
	assert_eq(spell.mp_cost, 40, "Reverse should cost 40 MP")
	assert_eq(spell.target_type, "global", "Reverse should target global")
	assert_true(spell.is_special, "Reverse should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.NECROMANCER, "Reverse belongs to Necromancer")


func test_confuse_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Confuse")

	assert_eq(spell.name, "Confuse", "Spell name should be Confuse")
	assert_eq(spell.mp_cost, 70, "Confuse should cost 70 MP")
	assert_eq(spell.target_type, "single_enemy", "Confuse should target single_enemy")
	assert_true(spell.is_special, "Confuse should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.NECROMANCER, "Confuse belongs to Necromancer")


# T3.1 — Summoner special spells

func test_sonic_boom_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Sonic Boom")

	assert_eq(spell.name, "Sonic Boom", "Spell name should be Sonic Boom")
	assert_eq(spell.mp_cost, 30, "Sonic Boom should cost 30 MP")
	assert_eq(spell.target_type, "global", "Sonic Boom should target global")
	assert_true(spell.is_special, "Sonic Boom should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.SUMMONER, "Sonic Boom belongs to Summoner")


func test_tower_heal_spell() -> void:
	var spell: Dictionary = SpellData.get_spell("Tower Heal")

	assert_eq(spell.name, "Tower Heal", "Spell name should be Tower Heal")
	assert_eq(spell.mp_cost, 40, "Tower Heal should cost 40 MP")
	assert_eq(spell.target_type, "all_allies", "Tower Heal should target all_allies")
	assert_true(spell.is_special, "Tower Heal should be a special spell")
	assert_eq(spell.master_type, Enums.MasterType.SUMMONER, "Tower Heal belongs to Summoner")


# T3.1 — Spell counts and validation

func test_all_masters_have_two_special_spells() -> void:
	var warlock_spells := SpellData.get_spells_for_master(Enums.MasterType.WARLOCK)
	var sorcerer_spells := SpellData.get_spells_for_master(Enums.MasterType.SORCERER)
	var wizard_spells := SpellData.get_spells_for_master(Enums.MasterType.WIZARD)
	var necromancer_spells := SpellData.get_spells_for_master(Enums.MasterType.NECROMANCER)
	var summoner_spells := SpellData.get_spells_for_master(Enums.MasterType.SUMMONER)

	assert_eq(warlock_spells.size(), 2, "Warlock should have 2 special spells")
	assert_eq(sorcerer_spells.size(), 2, "Sorcerer should have 2 special spells")
	assert_eq(wizard_spells.size(), 2, "Wizard should have 2 special spells")
	assert_eq(necromancer_spells.size(), 2, "Necromancer should have 2 special spells")
	assert_eq(summoner_spells.size(), 2, "Summoner should have 2 special spells")


func test_basic_spells_count() -> void:
	var basic_spells := SpellData.get_basic_spells()

	assert_eq(basic_spells.size(), 9, "Should have 9 basic spells")


func test_special_spells_count() -> void:
	var special_spells := SpellData.get_special_spells()

	assert_eq(special_spells.size(), 10, "Should have 10 special spells")


func test_total_spells_count() -> void:
	var all_spells := SpellData.get_all_spells()

	assert_eq(all_spells.size(), 19, "Should have 19 total spells (9 basic + 10 special)")


func test_get_nonexistent_spell() -> void:
	var spell := SpellData.get_spell("NonExistent")

	assert_true(spell.is_empty(), "Nonexistent spell should return empty dictionary")
