extends GutTest

## Tests for kingdom rotation in GameStateManager.
## Four kingdoms (Blue=0, Red=1, Green=2, Yellow=3) take turns.
## After Yellow finishes, turn number increments and cycles back to Blue.


var game_state: GameStateManager


func before_each() -> void:
	game_state = GameStateManager.new()


func after_each() -> void:
	game_state.free()


# T4.1 — Kingdom rotation basics

func test_starting_kingdom_is_blue() -> void:
	assert_eq(game_state.get_current_kingdom(), 0, "Starting kingdom should be Blue (0)")


func test_turn_number_starts_at_1() -> void:
	assert_eq(game_state.get_turn_number(), 1, "Turn number should start at 1")


func test_advance_kingdom_from_blue_to_red() -> void:
	assert_eq(game_state.get_current_kingdom(), 0, "Should start at Blue")

	game_state.advance_kingdom()
	assert_eq(game_state.get_current_kingdom(), 1, "Should advance to Red (1)")


func test_advance_kingdom_from_red_to_green() -> void:
	game_state.advance_kingdom()  # Blue -> Red
	assert_eq(game_state.get_current_kingdom(), 1, "Should be at Red")

	game_state.advance_kingdom()  # Red -> Green
	assert_eq(game_state.get_current_kingdom(), 2, "Should advance to Green (2)")


func test_advance_kingdom_from_green_to_yellow() -> void:
	game_state.advance_kingdom()  # Blue -> Red
	game_state.advance_kingdom()  # Red -> Green
	assert_eq(game_state.get_current_kingdom(), 2, "Should be at Green")

	game_state.advance_kingdom()  # Green -> Yellow
	assert_eq(game_state.get_current_kingdom(), 3, "Should advance to Yellow (3)")


# T4.1 — Kingdom cycling and turn increment

func test_advance_from_yellow_cycles_to_blue() -> void:
	game_state.advance_kingdom()  # Blue -> Red
	game_state.advance_kingdom()  # Red -> Green
	game_state.advance_kingdom()  # Green -> Yellow
	assert_eq(game_state.get_current_kingdom(), 3, "Should be at Yellow")

	game_state.advance_kingdom()  # Yellow -> Blue (new turn)
	assert_eq(game_state.get_current_kingdom(), 0, "Should cycle back to Blue (0)")


func test_turn_number_increments_after_full_cycle() -> void:
	assert_eq(game_state.get_turn_number(), 1, "Should start at turn 1")

	# Complete one full turn (all 4 kingdoms)
	game_state.advance_kingdom()  # Blue -> Red
	game_state.advance_kingdom()  # Red -> Green
	game_state.advance_kingdom()  # Green -> Yellow
	assert_eq(game_state.get_turn_number(), 1, "Turn should still be 1 before Yellow finishes")

	game_state.advance_kingdom()  # Yellow -> Blue (turn 2)
	assert_eq(game_state.get_turn_number(), 2, "Turn should increment to 2 after full cycle")


func test_multiple_turn_cycles() -> void:
	assert_eq(game_state.get_turn_number(), 1, "Should start at turn 1")

	# Turn 1 -> Turn 2
	for i in range(4):
		game_state.advance_kingdom()
	assert_eq(game_state.get_turn_number(), 2, "Should be at turn 2")
	assert_eq(game_state.get_current_kingdom(), 0, "Should be at Blue")

	# Turn 2 -> Turn 3
	for i in range(4):
		game_state.advance_kingdom()
	assert_eq(game_state.get_turn_number(), 3, "Should be at turn 3")
	assert_eq(game_state.get_current_kingdom(), 0, "Should be at Blue")


# T4.1 — Kingdom changed signal

func test_kingdom_changed_signal_emitted() -> void:
	watch_signals(game_state)

	game_state.advance_kingdom()

	assert_signal_emitted(game_state, "kingdom_changed", "Should emit kingdom_changed signal")


func test_kingdom_changed_signal_parameters() -> void:
	watch_signals(game_state)

	game_state.advance_kingdom()

	assert_signal_emitted(game_state, "kingdom_changed")

	var signal_params = get_signal_parameters(game_state, "kingdom_changed")
	assert_eq(signal_params[0], 0, "Old kingdom should be Blue (0)")
	assert_eq(signal_params[1], 1, "New kingdom should be Red (1)")


func test_kingdom_changed_signal_on_cycle() -> void:
	# Advance to Yellow
	for i in range(3):
		game_state.advance_kingdom()

	# Watch signals for the cycle back to Blue
	watch_signals(game_state)

	# Yellow -> Blue
	game_state.advance_kingdom()

	assert_signal_emitted(game_state, "kingdom_changed")

	var signal_params = get_signal_parameters(game_state, "kingdom_changed")
	assert_eq(signal_params[0], 3, "Old kingdom should be Yellow (3)")
	assert_eq(signal_params[1], 0, "New kingdom should be Blue (0)")


# T4.1 — Kingdom names

func test_get_kingdom_name() -> void:
	assert_eq(game_state.get_kingdom_name(0), "Blue", "Kingdom 0 should be Blue")
	assert_eq(game_state.get_kingdom_name(1), "Red", "Kingdom 1 should be Red")
	assert_eq(game_state.get_kingdom_name(2), "Green", "Kingdom 2 should be Green")
	assert_eq(game_state.get_kingdom_name(3), "Yellow", "Kingdom 3 should be Yellow")
	assert_eq(game_state.get_kingdom_name(99), "UNKNOWN", "Invalid kingdom should return UNKNOWN")
