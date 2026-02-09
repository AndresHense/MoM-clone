extends GutTest

## Tests for Enums: alignment, weapon types, force types, master types,
## building types, and status effects.


# T2.1 — Alignment enum

func test_alignment_has_3_values() -> void:
	assert_eq(Enums.Alignment.size(), 3, "Should have 3 alignment values")


func test_alignment_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in Enums.Alignment.values():
		assert_false(seen.has(value), "Duplicate Alignment value: %d" % value)
		seen[value] = true


func test_all_expected_alignments_exist() -> void:
	var expected := ["LAW", "CHAOS", "NEUTRAL"]
	for name in expected:
		assert_true(
			Enums.Alignment.has(name),
			"Alignment should have %s" % name
		)


# T2.1 — WeaponType enum

func test_weapon_type_has_17_values() -> void:
	assert_eq(Enums.WeaponType.size(), 17, "Should have 17 weapon types")


func test_weapon_type_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in Enums.WeaponType.values():
		assert_false(seen.has(value), "Duplicate WeaponType value: %d" % value)
		seen[value] = true


func test_all_expected_weapon_types_exist() -> void:
	var expected := [
		"NONE", "LIGHTNING", "H_THUNDER", "M_BLAST", "M_ARROW", "M_STORM",
		"FIRE_BALL", "F_PRESS", "C_BALL", "C_PRESS", "SPEAR", "SWORD",
		"SWORD_F", "HELLFIRE", "FIST", "DEATH_CRY", "ICE_SWORD"
	]
	for name in expected:
		assert_true(
			Enums.WeaponType.has(name),
			"WeaponType should have %s" % name
		)


# T2.1 — ForceType enum

func test_force_type_has_4_values() -> void:
	assert_eq(Enums.ForceType.size(), 4, "Should have 4 force types")


func test_force_type_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in Enums.ForceType.values():
		assert_false(seen.has(value), "Duplicate ForceType value: %d" % value)
		seen[value] = true


func test_all_expected_force_types_exist() -> void:
	var expected := ["FIRE", "WATER", "AIR", "EARTH"]
	for name in expected:
		assert_true(
			Enums.ForceType.has(name),
			"ForceType should have %s" % name
		)


# T2.1 — MasterType enum

func test_master_type_has_5_values() -> void:
	assert_eq(Enums.MasterType.size(), 5, "Should have 5 master types")


func test_master_type_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in Enums.MasterType.values():
		assert_false(seen.has(value), "Duplicate MasterType value: %d" % value)
		seen[value] = true


func test_all_expected_master_types_exist() -> void:
	var expected := ["WARLOCK", "SORCERER", "WIZARD", "NECROMANCER", "SUMMONER"]
	for name in expected:
		assert_true(
			Enums.MasterType.has(name),
			"MasterType should have %s" % name
		)


# T2.1 — BuildingType enum

func test_building_type_has_3_values() -> void:
	assert_eq(Enums.BuildingType.size(), 3, "Should have 3 building types")


func test_building_type_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in Enums.BuildingType.values():
		assert_false(seen.has(value), "Duplicate BuildingType value: %d" % value)
		seen[value] = true


func test_all_expected_building_types_exist() -> void:
	var expected := ["CASTLE", "FORTRESS", "TOWER"]
	for name in expected:
		assert_true(
			Enums.BuildingType.has(name),
			"BuildingType should have %s" % name
		)


# T2.1 — StatusEffect enum

func test_status_effect_has_6_values() -> void:
	assert_eq(Enums.StatusEffect.size(), 6, "Should have 6 status effects")


func test_status_effect_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in Enums.StatusEffect.values():
		assert_false(seen.has(value), "Duplicate StatusEffect value: %d" % value)
		seen[value] = true


func test_all_expected_status_effects_exist() -> void:
	var expected := ["SLEEP", "STONE", "CONFUSED", "QUICK", "SHIELDED", "FAST"]
	for name in expected:
		assert_true(
			Enums.StatusEffect.has(name),
			"StatusEffect should have %s" % name
		)
