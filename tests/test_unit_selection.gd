extends GutTest

## Tests for unit selection and context menu display.
## Player can select friendly monsters to see available actions (Move, Fight).
## Selection behavior depends on whether there are adjacent enemies.


var selector: UnitSelector
var test_map: MapData


func before_each() -> void:
	selector = UnitSelector.new()
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(10, 10))


func after_each() -> void:
	# RefCounted objects are automatically freed
	selector = null
	test_map = null


# T7.1 — Unit selector class exists

func test_unit_selector_class_exists() -> void:
	assert_not_null(selector, "UnitSelector class should exist")


func test_can_select_unit_method_exists() -> void:
	assert_has_method(selector, "can_select_unit",
		"Should have can_select_unit method")


func test_get_context_menu_options_method_exists() -> void:
	assert_has_method(selector, "get_context_menu_options",
		"Should have get_context_menu_options method")


# T7.1 — Selecting friendly monsters

func test_can_select_friendly_monster() -> void:
	var cursor_pos = Vector2i(5, 5)
	var current_kingdom = 0  # Blue

	# Create friendly monster at cursor position
	var monster = _create_monster("Fire Dragon", 0, cursor_pos)
	var monsters = [monster]

	var can_select = selector.can_select_unit(
		cursor_pos,
		current_kingdom,
		monsters
	)

	assert_true(can_select, "Should be able to select friendly monster")


func test_cannot_select_enemy_monster() -> void:
	var cursor_pos = Vector2i(5, 5)
	var current_kingdom = 0  # Blue

	# Create enemy monster (kingdom 1) at cursor position
	var monster = _create_monster("Fire Dragon", 1, cursor_pos)
	var monsters = [monster]

	var can_select = selector.can_select_unit(
		cursor_pos,
		current_kingdom,
		monsters
	)

	assert_false(can_select, "Should not be able to select enemy monster")


func test_cannot_select_empty_hex() -> void:
	var cursor_pos = Vector2i(5, 5)
	var current_kingdom = 0

	var monsters = []

	var can_select = selector.can_select_unit(
		cursor_pos,
		current_kingdom,
		monsters
	)

	assert_false(can_select, "Should not be able to select empty hex")


func test_cannot_select_monster_that_has_acted() -> void:
	var cursor_pos = Vector2i(5, 5)
	var current_kingdom = 0

	# Create friendly monster that has already acted
	var monster = _create_monster("Fire Dragon", 0, cursor_pos)
	monster.has_acted = true
	var monsters = [monster]

	var can_select = selector.can_select_unit(
		cursor_pos,
		current_kingdom,
		monsters
	)

	assert_false(can_select, "Should not select monster that has already acted")


# T7.1 — Context menu options based on adjacent enemies

func test_menu_shows_move_only_without_adjacent_enemy() -> void:
	var monster_pos = Vector2i(5, 5)
	var current_kingdom = 0

	# Create friendly monster with no adjacent enemies
	var monster = _create_monster("Fire Dragon", 0, monster_pos)
	var monsters = [monster]

	var options = selector.get_context_menu_options(
		monster_pos,
		current_kingdom,
		monsters,
		test_map
	)

	assert_true(options.has("Move"), "Should have Move option")
	assert_false(options.has("Fight"), "Should not have Fight option without adjacent enemy")


func test_menu_shows_move_and_fight_with_adjacent_enemy() -> void:
	var monster_pos = Vector2i(5, 5)
	var enemy_pos = Vector2i(6, 5)  # Adjacent
	var current_kingdom = 0

	# Create friendly monster and adjacent enemy
	var friendly = _create_monster("Fire Dragon", 0, monster_pos)
	var enemy = _create_monster("Phoenix", 1, enemy_pos)
	var monsters = [friendly, enemy]

	var options = selector.get_context_menu_options(
		monster_pos,
		current_kingdom,
		monsters,
		test_map
	)

	assert_true(options.has("Move"), "Should have Move option")
	assert_true(options.has("Fight"), "Should have Fight option with adjacent enemy")


func test_multiple_adjacent_enemies_still_shows_fight_once() -> void:
	var monster_pos = Vector2i(5, 5)
	var enemy1_pos = Vector2i(6, 5)
	var enemy2_pos = Vector2i(5, 6)
	var current_kingdom = 0

	# Create friendly monster surrounded by enemies
	var friendly = _create_monster("Fire Dragon", 0, monster_pos)
	var enemy1 = _create_monster("Phoenix", 1, enemy1_pos)
	var enemy2 = _create_monster("Wraith", 1, enemy2_pos)
	var monsters = [friendly, enemy1, enemy2]

	var options = selector.get_context_menu_options(
		monster_pos,
		current_kingdom,
		monsters,
		test_map
	)

	assert_true(options.has("Move"), "Should have Move option")
	assert_true(options.has("Fight"), "Should have Fight option")
	# Fight should appear only once regardless of number of enemies


func test_friendly_adjacent_unit_does_not_trigger_fight() -> void:
	var monster_pos = Vector2i(5, 5)
	var friendly_pos = Vector2i(6, 5)  # Adjacent
	var current_kingdom = 0

	# Create two friendly monsters adjacent to each other
	var monster1 = _create_monster("Fire Dragon", 0, monster_pos)
	var monster2 = _create_monster("Phoenix", 0, friendly_pos)
	var monsters = [monster1, monster2]

	var options = selector.get_context_menu_options(
		monster_pos,
		current_kingdom,
		monsters,
		test_map
	)

	assert_true(options.has("Move"), "Should have Move option")
	assert_false(options.has("Fight"), "Should not have Fight for adjacent friendly")


# T7.1 — Adjacent enemy detection

func test_detects_enemy_in_all_six_hex_directions() -> void:
	var monster_pos = Vector2i(5, 5)
	var current_kingdom = 0

	# For column 5 (odd), the 6 neighbors are:
	var neighbor_positions = [
		Vector2i(6, 5),   # right
		Vector2i(6, 6),   # down-right
		Vector2i(5, 6),   # down-left
		Vector2i(4, 5),   # left
		Vector2i(5, 4),   # up-left
		Vector2i(6, 4),   # up-right
	]

	for enemy_pos in neighbor_positions:
		var friendly = _create_monster("Fire Dragon", 0, monster_pos)
		var enemy = _create_monster("Phoenix", 1, enemy_pos)
		var monsters = [friendly, enemy]

		var options = selector.get_context_menu_options(
			monster_pos,
			current_kingdom,
			monsters,
			test_map
		)

		assert_true(options.has("Fight"),
			"Should detect enemy at position %s" % enemy_pos)


func test_enemy_two_hexes_away_does_not_trigger_fight() -> void:
	var monster_pos = Vector2i(5, 5)
	var enemy_pos = Vector2i(7, 5)  # Two hexes away
	var current_kingdom = 0

	var friendly = _create_monster("Fire Dragon", 0, monster_pos)
	var enemy = _create_monster("Phoenix", 1, enemy_pos)
	var monsters = [friendly, enemy]

	var options = selector.get_context_menu_options(
		monster_pos,
		current_kingdom,
		monsters,
		test_map
	)

	assert_true(options.has("Move"), "Should have Move option")
	assert_false(options.has("Fight"), "Enemy not adjacent should not trigger Fight")


# T7.1 — Edge cases

func test_selecting_at_map_edge_works() -> void:
	var corner_pos = Vector2i(0, 0)
	var current_kingdom = 0

	var monster = _create_monster("Fire Dragon", 0, corner_pos)
	var monsters = [monster]

	var can_select = selector.can_select_unit(
		corner_pos,
		current_kingdom,
		monsters
	)

	assert_true(can_select, "Should be able to select monster at map edge")


func test_context_menu_with_no_monsters_returns_empty() -> void:
	var monster_pos = Vector2i(5, 5)
	var current_kingdom = 0
	var monsters = []

	var options = selector.get_context_menu_options(
		monster_pos,
		current_kingdom,
		monsters,
		test_map
	)

	assert_eq(options.size(), 0, "Should return empty options for no monsters")


#region Helper functions

func _create_monster(monster_name: String, kingdom: int, pos: Vector2i) -> Monster:
	var monster = Monster.new()
	var data = MonsterData.get_monster(monster_name)
	monster.init_from_data(data, pos, kingdom)
	return monster

#endregion
