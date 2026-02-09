extends GutTest

## Tests for time of day cycling in GameStateManager.
## Time advances once per full turn (after all 4 kingdoms play).
## Cycles: MORNING -> DAYTIME -> EVENING -> NIGHT -> MORNING


var game_state: GameStateManager


func before_each() -> void:
	game_state = GameStateManager.new()


func after_each() -> void:
	game_state.free()


# T4.2 — Time of day basics

func test_time_starts_at_morning() -> void:
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.MORNING,
		"Time should start at MORNING")


func test_time_of_day_enum_exists() -> void:
	assert_eq(GameStateManager.TimeOfDay.MORNING, 0, "MORNING should be 0")
	assert_eq(GameStateManager.TimeOfDay.DAYTIME, 1, "DAYTIME should be 1")
	assert_eq(GameStateManager.TimeOfDay.EVENING, 2, "EVENING should be 2")
	assert_eq(GameStateManager.TimeOfDay.NIGHT, 3, "NIGHT should be 3")


# T4.2 — Time advances after full turn

func test_time_stays_morning_during_turn_1() -> void:
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.MORNING,
		"Should start at MORNING")

	# Blue -> Red -> Green (still turn 1)
	game_state.advance_kingdom()
	game_state.advance_kingdom()
	game_state.advance_kingdom()

	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.MORNING,
		"Time should remain MORNING during turn 1")


func test_time_advances_to_daytime_after_turn_1() -> void:
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.MORNING,
		"Should start at MORNING")

	# Complete turn 1 (all 4 kingdoms)
	for i in range(4):
		game_state.advance_kingdom()

	assert_eq(game_state.get_turn_number(), 2, "Should be at turn 2")
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.DAYTIME,
		"Time should advance to DAYTIME after turn 1")


func test_time_advances_to_evening_after_turn_2() -> void:
	# Complete turn 1 -> turn 2
	for i in range(4):
		game_state.advance_kingdom()

	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.DAYTIME,
		"Should be DAYTIME at turn 2")

	# Complete turn 2 -> turn 3
	for i in range(4):
		game_state.advance_kingdom()

	assert_eq(game_state.get_turn_number(), 3, "Should be at turn 3")
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.EVENING,
		"Time should advance to EVENING after turn 2")


func test_time_advances_to_night_after_turn_3() -> void:
	# Complete turns 1-2
	for i in range(8):
		game_state.advance_kingdom()

	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.EVENING,
		"Should be EVENING at turn 3")

	# Complete turn 3 -> turn 4
	for i in range(4):
		game_state.advance_kingdom()

	assert_eq(game_state.get_turn_number(), 4, "Should be at turn 4")
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.NIGHT,
		"Time should advance to NIGHT after turn 3")


# T4.2 — Time of day cycles back to morning

func test_time_cycles_back_to_morning_after_night() -> void:
	# Complete turns 1-3 (to get to NIGHT at turn 4)
	for i in range(12):
		game_state.advance_kingdom()

	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.NIGHT,
		"Should be NIGHT at turn 4")

	# Complete turn 4 -> turn 5
	for i in range(4):
		game_state.advance_kingdom()

	assert_eq(game_state.get_turn_number(), 5, "Should be at turn 5")
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.MORNING,
		"Time should cycle back to MORNING after NIGHT")


func test_multiple_time_cycles() -> void:
	# Turn 1: MORNING
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.MORNING,
		"Turn 1 should be MORNING")

	# Turn 2: DAYTIME
	for i in range(4):
		game_state.advance_kingdom()
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.DAYTIME,
		"Turn 2 should be DAYTIME")

	# Turn 3: EVENING
	for i in range(4):
		game_state.advance_kingdom()
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.EVENING,
		"Turn 3 should be EVENING")

	# Turn 4: NIGHT
	for i in range(4):
		game_state.advance_kingdom()
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.NIGHT,
		"Turn 4 should be NIGHT")

	# Turn 5: MORNING (cycle complete)
	for i in range(4):
		game_state.advance_kingdom()
	assert_eq(game_state.get_current_time_of_day(), GameStateManager.TimeOfDay.MORNING,
		"Turn 5 should be MORNING (cycled)")


# T4.2 — Time of day changed signal

func test_time_of_day_changed_signal_emitted() -> void:
	watch_signals(game_state)

	# Complete turn 1 to trigger time change
	for i in range(4):
		game_state.advance_kingdom()

	assert_signal_emitted(game_state, "time_of_day_changed",
		"Should emit time_of_day_changed signal when time advances")


func test_time_of_day_changed_signal_parameters() -> void:
	watch_signals(game_state)

	# Complete turn 1: MORNING -> DAYTIME
	for i in range(4):
		game_state.advance_kingdom()

	assert_signal_emitted(game_state, "time_of_day_changed")

	var signal_params = get_signal_parameters(game_state, "time_of_day_changed")
	assert_eq(signal_params[0], GameStateManager.TimeOfDay.MORNING,
		"Old time should be MORNING")
	assert_eq(signal_params[1], GameStateManager.TimeOfDay.DAYTIME,
		"New time should be DAYTIME")


func test_time_of_day_signal_not_emitted_within_turn() -> void:
	watch_signals(game_state)

	# Advance 3 kingdoms (not completing turn)
	for i in range(3):
		game_state.advance_kingdom()

	assert_signal_not_emitted(game_state, "time_of_day_changed",
		"Should NOT emit time_of_day_changed during turn")


# T4.2 — Time of day names

func test_get_time_of_day_name() -> void:
	assert_eq(game_state.get_time_of_day_name(GameStateManager.TimeOfDay.MORNING),
		"MORNING", "Time 0 should be MORNING")
	assert_eq(game_state.get_time_of_day_name(GameStateManager.TimeOfDay.DAYTIME),
		"DAYTIME", "Time 1 should be DAYTIME")
	assert_eq(game_state.get_time_of_day_name(GameStateManager.TimeOfDay.EVENING),
		"EVENING", "Time 2 should be EVENING")
	assert_eq(game_state.get_time_of_day_name(GameStateManager.TimeOfDay.NIGHT),
		"NIGHT", "Time 3 should be NIGHT")
	assert_eq(game_state.get_time_of_day_name(99),
		"UNKNOWN", "Invalid time should return UNKNOWN")
