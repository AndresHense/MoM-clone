extends GutTest

## Tests for MonsterData: static monster definitions, stats verification,
## and evolution chain validation.


# T2.2 — Monster data structure

func test_monster_data_class_exists() -> void:
	assert_not_null(MonsterData, "MonsterData class should exist")


func test_get_monster_returns_dictionary() -> void:
	var dragon := MonsterData.get_monster("Fire Dragon")
	assert_not_null(dragon, "Should return monster data")
	assert_true(dragon is Dictionary, "Should be a Dictionary")


func test_monster_has_required_properties() -> void:
	var dragon := MonsterData.get_monster("Fire Dragon")
	assert_true(dragon.has("name"), "Should have name")
	assert_true(dragon.has("base_hp"), "Should have base_hp")
	assert_true(dragon.has("mobility"), "Should have mobility")
	assert_true(dragon.has("movement_type"), "Should have movement_type")
	assert_true(dragon.has("weapon"), "Should have weapon")
	assert_true(dragon.has("alignment"), "Should have alignment")
	assert_true(dragon.has("evolves_to"), "Should have evolves_to")


# T2.2 — Sample monster verification (Warlock exclusive)

func test_fire_dragon_stats() -> void:
	var dragon := MonsterData.get_monster("Fire Dragon")
	assert_eq(dragon.name, "Fire Dragon", "Name should match")
	assert_eq(dragon.base_hp, 78, "Fire Dragon has 78 HP")
	assert_eq(dragon.mobility, 6, "Fire Dragon has 6 mobility")
	assert_eq(dragon.movement_type, TerrainData.MovementType.FIERY_LAND, "Fire Dragon uses Fiery Land")
	assert_eq(dragon.weapon, Enums.WeaponType.F_PRESS, "Fire Dragon uses F Press")
	assert_eq(dragon.alignment, Enums.Alignment.LAW, "Warlock monsters are Law")
	assert_eq(dragon.evolves_to, "", "Fire Dragon is final evolution")


func test_roamer_stats() -> void:
	var roamer := MonsterData.get_monster("Roamer")
	assert_eq(roamer.name, "Roamer")
	assert_eq(roamer.base_hp, 33)
	assert_eq(roamer.mobility, 5)
	assert_eq(roamer.movement_type, TerrainData.MovementType.SMALL_LAND)
	assert_eq(roamer.weapon, Enums.WeaponType.NONE, "Roamer has no weapon")
	assert_eq(roamer.alignment, Enums.Alignment.LAW)
	assert_eq(roamer.evolves_to, "Carthage", "Roamer evolves to Carthage")


func test_carthage_stats() -> void:
	var carthage := MonsterData.get_monster("Carthage")
	assert_eq(carthage.base_hp, 44)
	assert_eq(carthage.weapon, Enums.WeaponType.SPEAR)
	assert_eq(carthage.evolves_to, "Caesar", "Carthage evolves to Caesar")


# T2.2 — Sample monster verification (Sorcerer exclusive)

func test_ice_dragon_stats() -> void:
	var dragon := MonsterData.get_monster("Ice Dragon")
	assert_eq(dragon.base_hp, 88, "Ice Dragon has 88 HP")
	assert_eq(dragon.mobility, 6)
	assert_eq(dragon.movement_type, TerrainData.MovementType.BIG_TUNDRA, "Ice Dragon uses Big Tundra")
	assert_eq(dragon.weapon, Enums.WeaponType.C_PRESS)
	assert_eq(dragon.alignment, Enums.Alignment.LAW, "Sorcerer monsters are Law")


func test_angel_stats() -> void:
	var angel := MonsterData.get_monster("Angel")
	assert_eq(angel.base_hp, 30)
	assert_eq(angel.mobility, 6)
	assert_eq(angel.weapon, Enums.WeaponType.LIGHTNING)
	assert_eq(angel.evolves_to, "Archangel")


# T2.2 — Sample monster verification (Wizard exclusive)

func test_air_dragon_stats() -> void:
	var dragon := MonsterData.get_monster("Air Dragon")
	assert_eq(dragon.base_hp, 96, "Air Dragon has 96 HP")
	assert_eq(dragon.mobility, 8)
	assert_eq(dragon.weapon, Enums.WeaponType.FIRE_BALL)
	assert_eq(dragon.alignment, Enums.Alignment.CHAOS, "Wizard monsters are Chaos")


func test_barbarian_stats() -> void:
	var barb := MonsterData.get_monster("Barbarian")
	assert_eq(barb.base_hp, 34)
	assert_eq(barb.mobility, 5)
	assert_eq(barb.evolves_to, "Berserker")
	assert_eq(barb.alignment, Enums.Alignment.CHAOS)


# T2.2 — Sample monster verification (Necromancer exclusive)

func test_death_dragon_stats() -> void:
	var dragon := MonsterData.get_monster("Death Dragon")
	assert_eq(dragon.base_hp, 90)
	assert_eq(dragon.mobility, 6)
	assert_eq(dragon.weapon, Enums.WeaponType.C_PRESS)
	assert_eq(dragon.alignment, Enums.Alignment.CHAOS, "Necromancer monsters are Chaos")


func test_minotaur_stats() -> void:
	var mino := MonsterData.get_monster("Minotaur")
	assert_eq(mino.base_hp, 38)
	assert_eq(mino.mobility, 5)
	assert_eq(mino.weapon, Enums.WeaponType.NONE)
	assert_eq(mino.evolves_to, "Gorgon")


# T2.2 — Sample monster verification (Summoner exclusive)

func test_silver_dragon_stats() -> void:
	var dragon := MonsterData.get_monster("Silver Dragon")
	assert_eq(dragon.base_hp, 70)
	assert_eq(dragon.mobility, 7)
	assert_eq(dragon.weapon, Enums.WeaponType.C_PRESS)
	assert_eq(dragon.alignment, Enums.Alignment.NEUTRAL, "Summoner monsters are Neutral")


func test_gorem_stats() -> void:
	var gorem := MonsterData.get_monster("Gorem")
	assert_eq(gorem.base_hp, 30)
	assert_eq(gorem.mobility, 4)
	assert_eq(gorem.movement_type, TerrainData.MovementType.BIG_LAND)
	assert_eq(gorem.evolves_to, "Stone Gorem")


# T2.2 — Sample shared monsters

func test_troll_stats() -> void:
	var troll := MonsterData.get_monster("Troll")
	assert_eq(troll.base_hp, 40)
	assert_eq(troll.mobility, 4)
	assert_eq(troll.movement_type, TerrainData.MovementType.BIG_LAND)
	assert_eq(troll.evolves_to, "Giant")
	assert_eq(troll.alignment, Enums.Alignment.LAW, "Warlock+Sorcerer shared = Law")


func test_colossus_stats() -> void:
	var col := MonsterData.get_monster("Colossus")
	assert_eq(col.base_hp, 110)
	assert_eq(col.weapon, Enums.WeaponType.FIST)


func test_wraith_stats() -> void:
	var wraith := MonsterData.get_monster("Wraith")
	assert_eq(wraith.base_hp, 12)
	assert_eq(wraith.mobility, 3)
	assert_eq(wraith.weapon, Enums.WeaponType.DEATH_CRY)
	assert_eq(wraith.evolves_to, "Dark Wraith")
	assert_eq(wraith.alignment, Enums.Alignment.CHAOS, "Wizard+Necromancer shared = Chaos")


func test_pegasus_stats() -> void:
	var pegasus := MonsterData.get_monster("Pegasus")
	assert_eq(pegasus.base_hp, 30)
	assert_eq(pegasus.mobility, 7)
	assert_eq(pegasus.movement_type, TerrainData.MovementType.SKY)
	assert_eq(pegasus.evolves_to, "Mono Pegasus")
	assert_eq(pegasus.alignment, Enums.Alignment.LAW, "Wizard+Necromancer+Sorcerer includes Law")


# T2.2 — Evolution chain validation

func test_evolution_chains_are_valid() -> void:
	var all_monsters := MonsterData.get_all_monsters()
	for monster_name in all_monsters:
		var monster: Dictionary = all_monsters[monster_name]
		if monster.evolves_to != "":
			assert_true(
				all_monsters.has(monster.evolves_to),
				"%s evolves to %s, but %s doesn't exist" % [monster_name, monster.evolves_to, monster.evolves_to]
			)


func test_roamer_evolution_chain() -> void:
	var roamer := MonsterData.get_monster("Roamer")
	var carthage := MonsterData.get_monster("Carthage")
	var caesar := MonsterData.get_monster("Caesar")

	assert_eq(roamer.evolves_to, "Carthage")
	assert_eq(carthage.evolves_to, "Caesar")
	assert_eq(caesar.evolves_to, "", "Caesar is final evolution")


func test_troll_evolution_chain() -> void:
	var troll := MonsterData.get_monster("Troll")
	var giant := MonsterData.get_monster("Giant")
	var colossus := MonsterData.get_monster("Colossus")

	assert_eq(troll.evolves_to, "Giant")
	assert_eq(giant.evolves_to, "Colossus")
	assert_eq(colossus.evolves_to, "")


func test_no_circular_evolution() -> void:
	var all_monsters := MonsterData.get_all_monsters()
	for monster_name in all_monsters:
		var visited := {}
		var current: String = monster_name
		var max_depth := 10

		while current != "" and max_depth > 0:
			assert_false(
				visited.has(current),
				"Circular evolution detected at %s" % current
			)
			visited[current] = true
			var monster: Dictionary = all_monsters[current]
			current = monster.evolves_to
			max_depth -= 1

		assert_gt(max_depth, 0, "Evolution chain too long for %s" % monster_name)
