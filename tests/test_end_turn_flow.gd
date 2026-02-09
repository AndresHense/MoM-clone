extends GutTest

## Tests for end turn flow in GameStateManager.
## When END command is triggered, the system should:
## 1. Advance to next kingdom
## 2. Call start_kingdom_turn() for the new kingdom
## 3. After 4 kingdoms complete, increment turn number and advance time


var game_state: GameStateManager


func before_each() -> void:
	game_state = GameStateManager.new()


func after_each() -> void:
	game_state.free()


# T4.4 — End turn flow basics

func test_end_turn_method_exists() -> void:
	assert_has_method(game_state, "end_kingdom_turn",
		"GameStateManager should have end_kingdom_turn method")


func test_end_kingdom_turn_advances_to_next_kingdom() -> void:
	# Starting kingdom should be Blue (0)
	assert_eq(game_state.get_current_kingdom(), 0, "Should start at Blue kingdom")

	# End turn for Blue
	game_state.end_kingdom_turn([])

	# Should advance to Red (1)
	assert_eq(game_state.get_current_kingdom(), 1, "Should advance to Red kingdom")


func test_end_kingdom_turn_cycles_through_all_kingdoms() -> void:
	assert_eq(game_state.get_current_kingdom(), 0, "Start at Blue")

	game_state.end_kingdom_turn([])
	assert_eq(game_state.get_current_kingdom(), 1, "Blue -> Red")

	game_state.end_kingdom_turn([])
	assert_eq(game_state.get_current_kingdom(), 2, "Red -> Green")

	game_state.end_kingdom_turn([])
	assert_eq(game_state.get_current_kingdom(), 3, "Green -> Yellow")


# T4.4 — Turn number and time advancement

func test_end_kingdom_turn_increments_turn_after_full_cycle() -> void:
	assert_eq(game_state.get_turn_number(), 1, "Should start at turn 1")

	# Complete full cycle: Blue -> Red -> Green -> Yellow -> Blue
	for i in range(4):
		game_state.end_kingdom_turn([])

	# Should be back at Blue and turn should be 2
	assert_eq(game_state.get_current_kingdom(), 0, "Should cycle back to Blue")
	assert_eq(game_state.get_turn_number(), 2, "Should increment to turn 2")


func test_end_kingdom_turn_advances_time_after_full_cycle() -> void:
	var time_of_day = game_state.TimeOfDay

	assert_eq(game_state.get_current_time_of_day(), time_of_day.MORNING,
		"Should start at MORNING")

	# Complete full turn cycle
	for i in range(4):
		game_state.end_kingdom_turn([])

	# Time should advance to DAYTIME
	assert_eq(game_state.get_current_time_of_day(), time_of_day.DAYTIME,
		"Should advance to DAYTIME after full turn")


func test_end_kingdom_turn_time_cycles_correctly() -> void:
	var time_of_day = game_state.TimeOfDay

	# Turn 1 -> MORNING (starting state)
	assert_eq(game_state.get_current_time_of_day(), time_of_day.MORNING)

	# Complete turn 1
	for i in range(4):
		game_state.end_kingdom_turn([])

	# Turn 2 -> DAYTIME
	assert_eq(game_state.get_current_time_of_day(), time_of_day.DAYTIME)

	# Complete turn 2
	for i in range(4):
		game_state.end_kingdom_turn([])

	# Turn 3 -> EVENING
	assert_eq(game_state.get_current_time_of_day(), time_of_day.EVENING)

	# Complete turn 3
	for i in range(4):
		game_state.end_kingdom_turn([])

	# Turn 4 -> NIGHT
	assert_eq(game_state.get_current_time_of_day(), time_of_day.NIGHT)

	# Complete turn 4
	for i in range(4):
		game_state.end_kingdom_turn([])

	# Turn 5 -> cycles back to MORNING
	assert_eq(game_state.get_current_time_of_day(), time_of_day.MORNING)


# T4.4 — Monster reset integration

func test_end_kingdom_turn_resets_monsters_for_new_kingdom() -> void:
	# Create monsters for different kingdoms
	var blue_monster := _create_test_monster("Fire Dragon", 0, Vector2i(1, 1))
	var red_monster := _create_test_monster("Phoenix", 1, Vector2i(2, 2))

	# Mark them as having acted
	blue_monster.has_acted = true
	red_monster.has_acted = true

	var monsters: Array = [blue_monster, red_monster]

	# End Blue's turn (should reset Red's monsters)
	game_state.end_kingdom_turn(monsters)

	# Blue should still have acted (it's now Red's turn)
	assert_true(blue_monster.has_acted, "Blue monster should still have acted flag")

	# Red should be reset (it's their turn now)
	assert_false(red_monster.has_acted, "Red monster should be reset for their turn")


func test_end_kingdom_turn_resets_correct_kingdom_in_sequence() -> void:
	# Create monsters for all kingdoms
	var blue := _create_test_monster("Fire Dragon", 0, Vector2i(1, 1))
	var red := _create_test_monster("Phoenix", 1, Vector2i(2, 2))
	var green := _create_test_monster("Wraith", 2, Vector2i(3, 3))
	var yellow := _create_test_monster("Serpent", 3, Vector2i(4, 4))

	# All have acted
	blue.has_acted = true
	red.has_acted = true
	green.has_acted = true
	yellow.has_acted = true

	var monsters: Array = [blue, red, green, yellow]

	# Blue's turn ends -> Red's turn starts
	game_state.end_kingdom_turn(monsters)
	assert_false(red.has_acted, "Red should be reset")
	assert_true(blue.has_acted and green.has_acted and yellow.has_acted,
		"Others should still have acted")

	# Reset Red for next test
	red.has_acted = true

	# Red's turn ends -> Green's turn starts
	game_state.end_kingdom_turn(monsters)
	assert_false(green.has_acted, "Green should be reset")
	assert_true(blue.has_acted and red.has_acted and yellow.has_acted,
		"Others should still have acted")

	# Reset Green for next test
	green.has_acted = true

	# Green's turn ends -> Yellow's turn starts
	game_state.end_kingdom_turn(monsters)
	assert_false(yellow.has_acted, "Yellow should be reset")
	assert_true(blue.has_acted and red.has_acted and green.has_acted,
		"Others should still have acted")

	# Reset Yellow for next test
	yellow.has_acted = true

	# Yellow's turn ends -> Blue's turn starts (new turn)
	game_state.end_kingdom_turn(monsters)
	assert_false(blue.has_acted, "Blue should be reset for new turn")
	assert_true(red.has_acted and green.has_acted and yellow.has_acted,
		"Others should still have acted")


# T4.4 — Signal emissions

func test_end_kingdom_turn_emits_kingdom_changed_signal() -> void:
	watch_signals(game_state)

	game_state.end_kingdom_turn([])

	assert_signal_emitted(game_state, "kingdom_changed",
		"Should emit kingdom_changed signal")


func test_end_kingdom_turn_emits_kingdom_turn_started_signal() -> void:
	watch_signals(game_state)

	game_state.end_kingdom_turn([])

	assert_signal_emitted(game_state, "kingdom_turn_started",
		"Should emit kingdom_turn_started signal for new kingdom")


func test_end_kingdom_turn_emits_time_changed_after_full_cycle() -> void:
	watch_signals(game_state)

	# Complete 3 kingdom turns (Blue -> Red -> Green -> Yellow)
	for i in range(3):
		game_state.end_kingdom_turn([])

	# time_of_day_changed should NOT have been emitted yet
	assert_signal_emit_count(game_state, "time_of_day_changed", 0,
		"Should not emit time_of_day_changed until full turn completes")

	# Complete the 4th turn (Yellow -> Blue)
	game_state.end_kingdom_turn([])

	# NOW time_of_day_changed should be emitted
	assert_signal_emitted(game_state, "time_of_day_changed",
		"Should emit time_of_day_changed after full turn cycle")


#region Helper functions

## Helper to create a test monster
func _create_test_monster(name: String, kingdom: int, pos: Vector2i) -> Monster:
	var monster := Monster.new()
	var data := MonsterData.get_monster(name)
	monster.init_from_data(data, pos, kingdom)
	return monster

#endregion
