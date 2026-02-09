extends GutTest

## Tests for start-of-turn effects in GameStateManager.
## The start_kingdom_turn() method should reset has_acted flag for all
## monsters owned by the current kingdom, leaving other kingdoms' monsters unaffected.


var game_state: GameStateManager


func before_each() -> void:
	game_state = GameStateManager.new()


func after_each() -> void:
	game_state.free()


# T4.3 — Start-of-turn effects basics

func test_start_kingdom_turn_method_exists() -> void:
	assert_has_method(game_state, "start_kingdom_turn",
		"GameStateManager should have start_kingdom_turn method")


func test_kingdom_turn_started_signal_exists() -> void:
	assert_has_signal(game_state, "kingdom_turn_started",
		"GameStateManager should have kingdom_turn_started signal")


# T4.3 — Reset has_acted for current kingdom

func test_start_kingdom_turn_resets_has_acted_for_single_monster() -> void:
	# Create a monster for kingdom 0 (Blue) that has already acted
	var monster := _create_test_monster("Fire Dragon", 0, Vector2i(5, 5))
	monster.has_acted = true

	var monsters: Array = [monster]

	# Start turn for kingdom 0
	game_state.start_kingdom_turn(0, monsters)

	assert_false(monster.has_acted,
		"Monster should have has_acted reset to false")


func test_start_kingdom_turn_resets_multiple_monsters_same_kingdom() -> void:
	# Create 3 monsters for kingdom 1 (Red), all have acted
	var monster1 := _create_test_monster("Fire Dragon", 1, Vector2i(1, 1))
	var monster2 := _create_test_monster("Phoenix", 1, Vector2i(2, 2))
	var monster3 := _create_test_monster("Manticore", 1, Vector2i(3, 3))

	monster1.has_acted = true
	monster2.has_acted = true
	monster3.has_acted = true

	var monsters: Array = [monster1, monster2, monster3]

	# Start turn for kingdom 1
	game_state.start_kingdom_turn(1, monsters)

	assert_false(monster1.has_acted, "Monster 1 should be reset")
	assert_false(monster2.has_acted, "Monster 2 should be reset")
	assert_false(monster3.has_acted, "Monster 3 should be reset")


# T4.3 — Do not affect other kingdoms

func test_start_kingdom_turn_does_not_affect_other_kingdoms() -> void:
	# Create monsters for different kingdoms
	var blue_monster := _create_test_monster("Fire Dragon", 0, Vector2i(1, 1))
	var red_monster := _create_test_monster("Phoenix", 1, Vector2i(2, 2))
	var green_monster := _create_test_monster("Wraith", 2, Vector2i(3, 3))
	var yellow_monster := _create_test_monster("Serpent", 3, Vector2i(4, 4))

	# All have acted
	blue_monster.has_acted = true
	red_monster.has_acted = true
	green_monster.has_acted = true
	yellow_monster.has_acted = true

	var monsters: Array = [blue_monster, red_monster, green_monster, yellow_monster]

	# Start turn for kingdom 1 (Red) only
	game_state.start_kingdom_turn(1, monsters)

	# Only Red should be reset
	assert_true(blue_monster.has_acted, "Blue kingdom should not be affected")
	assert_false(red_monster.has_acted, "Red kingdom should be reset")
	assert_true(green_monster.has_acted, "Green kingdom should not be affected")
	assert_true(yellow_monster.has_acted, "Yellow kingdom should not be affected")


func test_start_kingdom_turn_handles_mixed_has_acted_states() -> void:
	# Create monsters where some have acted and some haven't
	var monster1 := _create_test_monster("Fire Dragon", 2, Vector2i(1, 1))
	var monster2 := _create_test_monster("Phoenix", 2, Vector2i(2, 2))
	var monster3 := _create_test_monster("Manticore", 2, Vector2i(3, 3))

	monster1.has_acted = true
	monster2.has_acted = false  # Already false
	monster3.has_acted = true

	var monsters: Array = [monster1, monster2, monster3]

	# Start turn for kingdom 2
	game_state.start_kingdom_turn(2, monsters)

	# All should be false
	assert_false(monster1.has_acted, "Monster 1 should be reset")
	assert_false(monster2.has_acted, "Monster 2 should remain false")
	assert_false(monster3.has_acted, "Monster 3 should be reset")


# T4.3 — Signal emission

func test_kingdom_turn_started_signal_emitted() -> void:
	watch_signals(game_state)

	var monsters: Array = []
	game_state.start_kingdom_turn(0, monsters)

	assert_signal_emitted(game_state, "kingdom_turn_started",
		"Should emit kingdom_turn_started signal")


func test_kingdom_turn_started_signal_parameters() -> void:
	watch_signals(game_state)

	var monsters: Array = []
	game_state.start_kingdom_turn(2, monsters)

	assert_signal_emitted(game_state, "kingdom_turn_started")

	var signal_params = get_signal_parameters(game_state, "kingdom_turn_started")
	assert_eq(signal_params[0], 2, "Signal should contain the kingdom index")


func test_kingdom_turn_started_signal_for_each_kingdom() -> void:
	watch_signals(game_state)

	var monsters: Array = []

	# Test all 4 kingdoms
	for kingdom in range(4):
		game_state.start_kingdom_turn(kingdom, monsters)

	assert_signal_emit_count(game_state, "kingdom_turn_started", 4,
		"Should emit signal once per kingdom")


# T4.3 — Edge cases

func test_start_kingdom_turn_with_empty_monster_array() -> void:
	# Should not crash with empty array
	var monsters: Array = []

	game_state.start_kingdom_turn(0, monsters)

	# Just verify no crash - if we get here, test passes
	pass_test("Should handle empty monster array without crashing")


func test_start_kingdom_turn_with_no_matching_monsters() -> void:
	# Create monsters for kingdoms 1, 2, 3 but not 0
	var monster1 := _create_test_monster("Fire Dragon", 1, Vector2i(1, 1))
	var monster2 := _create_test_monster("Phoenix", 2, Vector2i(2, 2))
	var monster3 := _create_test_monster("Wraith", 3, Vector2i(3, 3))

	monster1.has_acted = true
	monster2.has_acted = true
	monster3.has_acted = true

	var monsters: Array = [monster1, monster2, monster3]

	# Start turn for kingdom 0 (no monsters)
	game_state.start_kingdom_turn(0, monsters)

	# All should remain unchanged
	assert_true(monster1.has_acted, "Kingdom 1 monster unaffected")
	assert_true(monster2.has_acted, "Kingdom 2 monster unaffected")
	assert_true(monster3.has_acted, "Kingdom 3 monster unaffected")


#region Helper functions

## Helper to create a test monster
func _create_test_monster(name: String, kingdom: int, pos: Vector2i) -> Monster:
	var monster := Monster.new()
	var data := MonsterData.get_monster(name)
	monster.init_from_data(data, pos, kingdom)
	return monster

#endregion
