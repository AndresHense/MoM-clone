extends GutTest

const GameStateManager = preload("res://scripts/game_state_manager.gd")

var game_state_manager: GameStateManager


func before_each():
	game_state_manager = GameStateManager.new()
	add_child_autofree(game_state_manager)


func test_initial_state_is_exploring():
	assert_eq(
		game_state_manager.get_current_state(),
		GameStateManager.State.EXPLORING,
		"Initial state should be EXPLORING"
	)


func test_state_change_emits_signal_with_correct_parameters():
	watch_signals(game_state_manager)
	
	game_state_manager.change_state(GameStateManager.State.ACTION_MENU)
	
	assert_signal_emitted(game_state_manager, "state_changed")
	
	var signal_params = get_signal_parameters(game_state_manager, "state_changed")
	assert_eq(
		signal_params[0],
		GameStateManager.State.EXPLORING,
		"Old state should be EXPLORING"
	)
	assert_eq(
		signal_params[1],
		GameStateManager.State.ACTION_MENU,
		"New state should be ACTION_MENU"
	)


func test_invalid_transitions_are_blocked():
	game_state_manager.change_state(GameStateManager.State.PAUSED)
	
	var old_state: int = game_state_manager.get_current_state()
	game_state_manager.change_state(GameStateManager.State.DIALOGUE)
	
	assert_eq(
		game_state_manager.get_current_state(),
		old_state,
		"Should not transition from PAUSED to DIALOGUE"
	)


func test_valid_transitions_from_exploring():
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.ACTION_MENU),
		"Should be able to transition from EXPLORING to ACTION_MENU"
	)
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.DIALOGUE),
		"Should be able to transition from EXPLORING to DIALOGUE"
	)
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.PAUSED),
		"Should be able to transition from EXPLORING to PAUSED"
	)


func test_valid_transitions_from_action_menu():
	game_state_manager.change_state(GameStateManager.State.ACTION_MENU)
	
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.EXPLORING),
		"Should be able to transition from ACTION_MENU to EXPLORING"
	)
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.DIALOGUE),
		"Should be able to transition from ACTION_MENU to DIALOGUE"
	)
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.PAUSED),
		"Should be able to transition from ACTION_MENU to PAUSED"
	)


func test_valid_transitions_from_dialogue():
	game_state_manager.change_state(GameStateManager.State.DIALOGUE)
	
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.EXPLORING),
		"Should be able to transition from DIALOGUE to EXPLORING"
	)
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.PAUSED),
		"Should be able to transition from DIALOGUE to PAUSED"
	)
	assert_false(
		game_state_manager.can_transition_to(GameStateManager.State.ACTION_MENU),
		"Should not be able to transition from DIALOGUE to ACTION_MENU"
	)


func test_valid_transitions_from_paused():
	game_state_manager.change_state(GameStateManager.State.PAUSED)
	
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.EXPLORING),
		"Should be able to transition from PAUSED to EXPLORING"
	)
	assert_false(
		game_state_manager.can_transition_to(GameStateManager.State.ACTION_MENU),
		"Should not be able to transition from PAUSED to ACTION_MENU"
	)
	assert_false(
		game_state_manager.can_transition_to(GameStateManager.State.DIALOGUE),
		"Should not be able to transition from PAUSED to DIALOGUE"
	)


func test_get_state_name_returns_correct_strings():
	assert_eq(
		game_state_manager.get_state_name(GameStateManager.State.EXPLORING),
		"EXPLORING",
		"Should return 'EXPLORING' for EXPLORING state"
	)
	assert_eq(
		game_state_manager.get_state_name(GameStateManager.State.ACTION_MENU),
		"ACTION_MENU",
		"Should return 'ACTION_MENU' for ACTION_MENU state"
	)
	assert_eq(
		game_state_manager.get_state_name(GameStateManager.State.DIALOGUE),
		"DIALOGUE",
		"Should return 'DIALOGUE' for DIALOGUE state"
	)
	assert_eq(
		game_state_manager.get_state_name(GameStateManager.State.PAUSED),
		"PAUSED",
		"Should return 'PAUSED' for PAUSED state"
	)
	assert_eq(
		game_state_manager.get_state_name(999),
		"UNKNOWN",
		"Should return 'UNKNOWN' for invalid state"
	)


func test_same_state_transition_is_allowed():
	assert_true(
		game_state_manager.can_transition_to(GameStateManager.State.EXPLORING),
		"Should allow staying in the same state"
	)
