extends GutTest

## Tests for TerrainData: terrain/movement enums, movement costs,
## defense ratings, and passability checks.


# T1.1 — Enums

func test_terrain_type_has_13_values() -> void:
	assert_eq(TerrainData.TerrainType.size(), 13, "Should have 13 terrain types")


func test_movement_type_has_12_values() -> void:
	assert_eq(TerrainData.MovementType.size(), 12, "Should have 12 movement types")


func test_terrain_type_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in TerrainData.TerrainType.values():
		assert_false(seen.has(value), "Duplicate TerrainType value: %d" % value)
		seen[value] = true


func test_movement_type_values_are_distinct() -> void:
	var seen: Dictionary = {}
	for value in TerrainData.MovementType.values():
		assert_false(seen.has(value), "Duplicate MovementType value: %d" % value)
		seen[value] = true


func test_all_expected_terrain_types_exist() -> void:
	var expected := [
		"CASTLE", "FORTRESS", "TOWER", "PLAIN", "FOREST", "RIVER",
		"OCEAN", "DESERT", "ROCKY_TRACTS", "MOUNTAINS", "VOLCANOES",
		"SWAMP", "TUNDRA",
	]
	for name in expected:
		assert_true(
			TerrainData.TerrainType.has(name),
			"TerrainType should have %s" % name
		)


func test_all_expected_movement_types_exist() -> void:
	var expected := [
		"HIGH_SKY", "SKY", "FIERY_SKY", "LOW_SKY",
		"BIG_OCEAN", "SMALL_OCEAN",
		"BIG_LAND", "SMALL_LAND", "FIERY_LAND", "DUNE",
		"BIG_TUNDRA", "SMALL_TUNDRA",
	]
	for name in expected:
		assert_true(
			TerrainData.MovementType.has(name),
			"MovementType should have %s" % name
		)


# T1.2 — Movement costs

func test_flyer_on_plain_costs_1() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.PLAIN, TerrainData.MovementType.HIGH_SKY)
	assert_eq(cost, 1, "High sky flyers cost 1 to traverse plain")


func test_big_ocean_on_ocean_costs_1() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.OCEAN, TerrainData.MovementType.BIG_OCEAN)
	assert_eq(cost, 1, "Big ocean type costs 1 on ocean (home terrain)")


func test_land_unit_on_ocean_is_impassable() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.OCEAN, TerrainData.MovementType.BIG_LAND)
	assert_eq(cost, -1, "Land units cannot traverse ocean")


func test_fiery_land_on_volcano_costs_1() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.VOLCANOES, TerrainData.MovementType.FIERY_LAND)
	assert_eq(cost, 1, "Fiery land costs 1 on volcano (home terrain)")


func test_sky_on_swamp_is_impassable() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.SWAMP, TerrainData.MovementType.SKY)
	assert_eq(cost, -1, "Sky type cannot traverse swamp")


func test_small_ocean_on_river_costs_1() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.RIVER, TerrainData.MovementType.SMALL_OCEAN)
	assert_eq(cost, 1, "Small ocean costs 1 on river (home terrain)")


func test_big_land_on_river_is_impassable() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.RIVER, TerrainData.MovementType.BIG_LAND)
	assert_eq(cost, -1, "Big land cannot traverse river")


func test_dune_on_desert_costs_1() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.DESERT, TerrainData.MovementType.DUNE)
	assert_eq(cost, 1, "Dune type costs 1 in desert (home terrain)")


func test_big_tundra_on_tundra_costs_1() -> void:
	var cost := TerrainData.get_movement_cost(
			TerrainData.TerrainType.TUNDRA, TerrainData.MovementType.BIG_TUNDRA)
	assert_eq(cost, 1, "Big tundra costs 1 on tundra (home terrain)")


# T1.3 — Defense ratings

func test_high_sky_defense_30_on_plain() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.PLAIN, TerrainData.MovementType.HIGH_SKY)
	assert_eq(rating, 30, "High sky has 30% defense on plain")


func test_big_ocean_defense_80_on_ocean() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.OCEAN, TerrainData.MovementType.BIG_OCEAN)
	assert_eq(rating, 80, "Big ocean has 80% defense in ocean (home)")


func test_fiery_land_defense_70_on_volcano() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.VOLCANOES, TerrainData.MovementType.FIERY_LAND)
	assert_eq(rating, 70, "Fiery land has 70% defense on volcano")


func test_impassable_terrain_returns_negative_defense() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.OCEAN, TerrainData.MovementType.BIG_LAND)
	assert_eq(rating, -1, "Impassable terrain returns -1 defense")


func test_small_land_has_60_defense_in_castle() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.CASTLE, TerrainData.MovementType.SMALL_LAND)
	assert_eq(rating, 60, "Small land has 60% defense in castle")


func test_small_ocean_has_80_defense_in_river() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.RIVER, TerrainData.MovementType.SMALL_OCEAN)
	assert_eq(rating, 80, "Small ocean has 80% defense in river (home)")


func test_high_sky_has_60_defense_in_swamp() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.SWAMP, TerrainData.MovementType.HIGH_SKY)
	assert_eq(rating, 60, "High sky has 60% defense in swamp")


func test_fiery_sky_has_70_defense_in_swamp() -> void:
	var rating := TerrainData.get_defense_rating(
			TerrainData.TerrainType.SWAMP, TerrainData.MovementType.FIERY_SKY)
	assert_eq(rating, 70, "Fiery sky has 70% defense in swamp")


# T1.4 — Passability

func test_high_sky_passable_on_all_terrain() -> void:
	for terrain in TerrainData.TerrainType.values():
		assert_true(
			TerrainData.is_passable(terrain, TerrainData.MovementType.HIGH_SKY),
			"High sky should be passable on all terrain (index %d)" % terrain
		)


func test_sky_impassable_on_swamp() -> void:
	assert_false(
		TerrainData.is_passable(TerrainData.TerrainType.SWAMP, TerrainData.MovementType.SKY),
		"Sky cannot enter swamp"
	)


func test_land_units_cannot_enter_ocean() -> void:
	var land_types := [
		TerrainData.MovementType.BIG_LAND,
		TerrainData.MovementType.SMALL_LAND,
		TerrainData.MovementType.FIERY_LAND,
		TerrainData.MovementType.DUNE,
		TerrainData.MovementType.BIG_TUNDRA,
		TerrainData.MovementType.SMALL_TUNDRA,
	]
	for mt in land_types:
		assert_false(
			TerrainData.is_passable(TerrainData.TerrainType.OCEAN, mt),
			"Land movement type %d cannot enter ocean" % mt
		)


func test_fiery_types_can_enter_volcanoes() -> void:
	assert_true(
		TerrainData.is_passable(
				TerrainData.TerrainType.VOLCANOES, TerrainData.MovementType.FIERY_LAND),
		"Fiery land can enter volcanoes"
	)
	assert_true(
		TerrainData.is_passable(
				TerrainData.TerrainType.VOLCANOES, TerrainData.MovementType.FIERY_SKY),
		"Fiery sky can enter volcanoes"
	)


func test_aquatic_cannot_traverse_mountains() -> void:
	assert_false(
		TerrainData.is_passable(
				TerrainData.TerrainType.MOUNTAINS, TerrainData.MovementType.BIG_OCEAN),
		"Big ocean cannot traverse mountains"
	)
	assert_false(
		TerrainData.is_passable(
				TerrainData.TerrainType.MOUNTAINS, TerrainData.MovementType.SMALL_OCEAN),
		"Small ocean cannot traverse mountains"
	)


func test_is_passable_consistent_with_movement_cost() -> void:
	for terrain in TerrainData.TerrainType.values():
		for mt in TerrainData.MovementType.values():
			var cost := TerrainData.get_movement_cost(terrain, mt)
			var passable := TerrainData.is_passable(terrain, mt)
			assert_eq(
				passable, cost != -1,
				"is_passable must match cost != -1 for terrain %d, movement %d" % [terrain, mt]
			)
