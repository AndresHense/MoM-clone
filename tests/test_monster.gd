extends GutTest

## Tests for Monster: live in-game monster instances with HP, level, position,
## and status effects.


# T2.3 — Monster instance creation

func test_monster_class_exists() -> void:
	var monster := Monster.new()
	assert_not_null(monster, "Monster class should exist")


func test_create_monster_from_data() -> void:
	var dragon_data: Dictionary = MonsterData.get_monster("Fire Dragon")
	var monster := Monster.new()
	monster.init_from_data(dragon_data, Vector2i(5, 10), 0)

	assert_eq(monster.monster_name, "Fire Dragon", "Name should match data")
	assert_eq(monster.base_hp, 78, "Base HP should match data")
	assert_eq(monster.hp, 78, "HP should default to base_hp")
	assert_eq(monster.max_hp, 78, "Max HP should default to base_hp")
	assert_eq(monster.mobility, 6, "Mobility should match data")
	assert_eq(monster.movement_type, TerrainData.MovementType.FIERY_LAND, "Movement type should match")
	assert_eq(monster.weapon, Enums.WeaponType.F_PRESS, "Weapon should match")
	assert_eq(monster.alignment, Enums.Alignment.LAW, "Alignment should match")
	assert_eq(monster.evolves_to, "", "Evolution should match")


func test_monster_position_set_correctly() -> void:
	var roamer_data: Dictionary = MonsterData.get_monster("Roamer")
	var monster := Monster.new()
	monster.init_from_data(roamer_data, Vector2i(3, 7), 1)

	assert_eq(monster.position, Vector2i(3, 7), "Position should be set correctly")


func test_monster_owner_set_correctly() -> void:
	var troll_data: Dictionary = MonsterData.get_monster("Troll")
	var monster := Monster.new()
	monster.init_from_data(troll_data, Vector2i(0, 0), 2)

	assert_eq(monster.owner_index, 2, "Owner should be kingdom 2 (Green)")


# T2.3 — Monster default values

func test_level_starts_at_1() -> void:
	var angel_data: Dictionary = MonsterData.get_monster("Angel")
	var monster := Monster.new()
	monster.init_from_data(angel_data, Vector2i(0, 0), 0)

	assert_eq(monster.level, 1, "Level should start at 1")


func test_experience_starts_at_0() -> void:
	var wraith_data: Dictionary = MonsterData.get_monster("Wraith")
	var monster := Monster.new()
	monster.init_from_data(wraith_data, Vector2i(0, 0), 0)

	assert_eq(monster.experience, 0, "Experience should start at 0")


func test_has_acted_starts_false() -> void:
	var rock_data: Dictionary = MonsterData.get_monster("Rock")
	var monster := Monster.new()
	monster.init_from_data(rock_data, Vector2i(0, 0), 0)

	assert_false(monster.has_acted, "has_acted should start false")


func test_status_effects_starts_empty() -> void:
	var gorem_data: Dictionary = MonsterData.get_monster("Gorem")
	var monster := Monster.new()
	monster.init_from_data(gorem_data, Vector2i(0, 0), 0)

	assert_eq(monster.status_effects.size(), 0, "Status effects should start empty")


# T2.3 — Monster HP management

func test_take_damage_reduces_hp() -> void:
	var troll_data: Dictionary = MonsterData.get_monster("Troll")
	var monster := Monster.new()
	monster.init_from_data(troll_data, Vector2i(0, 0), 0)

	monster.take_damage(15)
	assert_eq(monster.hp, 25, "HP should be reduced by damage amount (40 - 15 = 25)")


func test_take_damage_cannot_go_below_zero() -> void:
	var wraith_data: Dictionary = MonsterData.get_monster("Wraith")
	var monster := Monster.new()
	monster.init_from_data(wraith_data, Vector2i(0, 0), 0)

	monster.take_damage(999)
	assert_eq(monster.hp, 0, "HP cannot go below 0")


func test_heal_increases_hp() -> void:
	var dragon_data: Dictionary = MonsterData.get_monster("Fire Dragon")
	var monster := Monster.new()
	monster.init_from_data(dragon_data, Vector2i(0, 0), 0)

	monster.take_damage(30)  # HP = 48
	monster.heal(10)
	assert_eq(monster.hp, 58, "HP should increase by heal amount")


func test_heal_cannot_exceed_max_hp() -> void:
	var angel_data: Dictionary = MonsterData.get_monster("Angel")
	var monster := Monster.new()
	monster.init_from_data(angel_data, Vector2i(0, 0), 0)

	monster.heal(999)
	assert_eq(monster.hp, monster.max_hp, "HP cannot exceed max_hp")


func test_is_alive_when_hp_above_zero() -> void:
	var roamer_data: Dictionary = MonsterData.get_monster("Roamer")
	var monster := Monster.new()
	monster.init_from_data(roamer_data, Vector2i(0, 0), 0)

	assert_true(monster.is_alive(), "Monster with HP > 0 should be alive")


func test_is_dead_when_hp_zero() -> void:
	var cyclops_data: Dictionary = MonsterData.get_monster("Cyclops")
	var monster := Monster.new()
	monster.init_from_data(cyclops_data, Vector2i(0, 0), 0)

	monster.take_damage(999)
	assert_false(monster.is_alive(), "Monster with HP = 0 should be dead")


# T2.3 — Monster status effects

func test_add_status_effect() -> void:
	var soldier_data: Dictionary = MonsterData.get_monster("Soldier")
	var monster := Monster.new()
	monster.init_from_data(soldier_data, Vector2i(0, 0), 0)

	monster.add_status_effect(Enums.StatusEffect.SLEEP)
	assert_true(monster.has_status_effect(Enums.StatusEffect.SLEEP), "Should have SLEEP status")
	assert_eq(monster.status_effects.size(), 1, "Should have 1 status effect")


func test_remove_status_effect() -> void:
	var barbarian_data: Dictionary = MonsterData.get_monster("Barbarian")
	var monster := Monster.new()
	monster.init_from_data(barbarian_data, Vector2i(0, 0), 0)

	monster.add_status_effect(Enums.StatusEffect.STONE)
	monster.remove_status_effect(Enums.StatusEffect.STONE)
	assert_false(monster.has_status_effect(Enums.StatusEffect.STONE), "Should not have STONE status")
	assert_eq(monster.status_effects.size(), 0, "Should have 0 status effects")


func test_multiple_status_effects() -> void:
	var unicorn_data: Dictionary = MonsterData.get_monster("Unicorn")
	var monster := Monster.new()
	monster.init_from_data(unicorn_data, Vector2i(0, 0), 0)

	monster.add_status_effect(Enums.StatusEffect.QUICK)
	monster.add_status_effect(Enums.StatusEffect.SHIELDED)
	monster.add_status_effect(Enums.StatusEffect.FAST)

	assert_eq(monster.status_effects.size(), 3, "Should have 3 status effects")
	assert_true(monster.has_status_effect(Enums.StatusEffect.QUICK), "Should have QUICK")
	assert_true(monster.has_status_effect(Enums.StatusEffect.SHIELDED), "Should have SHIELDED")
	assert_true(monster.has_status_effect(Enums.StatusEffect.FAST), "Should have FAST")


func test_clear_all_status_effects() -> void:
	var phoenix_data: Dictionary = MonsterData.get_monster("Phoenix")
	var monster := Monster.new()
	monster.init_from_data(phoenix_data, Vector2i(0, 0), 0)

	monster.add_status_effect(Enums.StatusEffect.SLEEP)
	monster.add_status_effect(Enums.StatusEffect.CONFUSED)
	monster.clear_status_effects()

	assert_eq(monster.status_effects.size(), 0, "All status effects should be cleared")


# T2.3 — Monster level and experience

func test_gain_experience() -> void:
	var lizard_data: Dictionary = MonsterData.get_monster("Lizard Man")
	var monster := Monster.new()
	monster.init_from_data(lizard_data, Vector2i(0, 0), 0)

	monster.gain_experience(50)
	assert_eq(monster.experience, 50, "Experience should increase")


func test_level_up_increases_level() -> void:
	var gorgon_data: Dictionary = MonsterData.get_monster("Gorgon")
	var monster := Monster.new()
	monster.init_from_data(gorgon_data, Vector2i(0, 0), 0)

	monster.level_up()
	assert_eq(monster.level, 2, "Level should increase to 2")


func test_level_up_increases_max_hp() -> void:
	var mermaid_data: Dictionary = MonsterData.get_monster("Mermaid")
	var monster := Monster.new()
	monster.init_from_data(mermaid_data, Vector2i(0, 0), 0)

	var original_max_hp := monster.max_hp
	monster.level_up()
	assert_gt(monster.max_hp, original_max_hp, "Max HP should increase on level up")


func test_level_up_restores_hp() -> void:
	var giant_data: Dictionary = MonsterData.get_monster("Giant")
	var monster := Monster.new()
	monster.init_from_data(giant_data, Vector2i(0, 0), 0)

	monster.take_damage(30)
	monster.level_up()
	assert_eq(monster.hp, monster.max_hp, "HP should be restored to new max_hp on level up")
