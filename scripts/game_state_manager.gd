extends Node
class_name GameStateManager

## Manages the game state machine for a hex-based strategy game.
## Controls state transitions and validates which transitions are allowed.

signal state_changed(old_state: int, new_state: int)
signal turn_changed(old_turn: int, new_turn: int)
signal phase_changed(old_phase: int, new_phase: int)
signal kingdom_changed(old_kingdom: int, new_kingdom: int)
signal time_of_day_changed(old_time: int, new_time: int)
signal kingdom_turn_started(kingdom: int)

enum State {
	EXPLORING,
	ACTION_MENU,
	DIALOGUE,
	PAUSED,
}

enum TurnState {
	PLAYER_TURN,
	ENEMY_TURN,
	TURN_TRANSITION,
}

enum GamePhase {
	SETUP,
	PLAYING,
	ENDED,
}

enum TimeOfDay {
	MORNING,
	DAYTIME,
	EVENING,
	NIGHT,
}

var _current_state: int = State.EXPLORING
var _current_turn: int = TurnState.PLAYER_TURN
var _current_phase: int = GamePhase.SETUP

# Kingdom rotation (0=Blue, 1=Red, 2=Green, 3=Yellow)
var _current_kingdom: int = 0
var _turn_number: int = 1

# Time of day (advances once per full turn)
var _current_time_of_day: int = TimeOfDay.MORNING

var _valid_transitions: Dictionary = {
	State.EXPLORING: [State.ACTION_MENU, State.DIALOGUE, State.PAUSED],
	State.ACTION_MENU: [State.EXPLORING, State.DIALOGUE, State.PAUSED],
	State.DIALOGUE: [State.EXPLORING, State.PAUSED],
	State.PAUSED: [State.EXPLORING],
}

var _valid_turn_transitions: Dictionary = {
	TurnState.PLAYER_TURN: [TurnState.TURN_TRANSITION],
	TurnState.ENEMY_TURN: [TurnState.TURN_TRANSITION],
	TurnState.TURN_TRANSITION: [TurnState.PLAYER_TURN, TurnState.ENEMY_TURN],
}

var _valid_phase_transitions: Dictionary = {
	GamePhase.SETUP: [GamePhase.PLAYING],
	GamePhase.PLAYING: [GamePhase.ENDED],
	GamePhase.ENDED: [],
}


func _ready() -> void:
	pass


func get_current_state() -> int:
	return _current_state


func get_current_turn() -> int:
	return _current_turn


func get_current_phase() -> int:
	return _current_phase


func get_current_kingdom() -> int:
	return _current_kingdom


func get_turn_number() -> int:
	return _turn_number


func get_current_time_of_day() -> int:
	return _current_time_of_day


func change_state(new_state: int) -> void:
	if not can_transition_to(new_state):
		push_warning("Invalid state transition from %s to %s" % [
			get_state_name(_current_state),
			get_state_name(new_state)
		])
		return
	
	var old_state: int = _current_state
	_current_state = new_state
	state_changed.emit(old_state, new_state)


func can_transition_to(state: int) -> bool:
	if state == _current_state:
		return true
	
	if not _valid_transitions.has(_current_state):
		return false
	
	return state in _valid_transitions[_current_state]


func get_state_name(state: int) -> String:
	match state:
		State.EXPLORING:
			return "EXPLORING"
		State.ACTION_MENU:
			return "ACTION_MENU"
		State.DIALOGUE:
			return "DIALOGUE"
		State.PAUSED:
			return "PAUSED"
		_:
			return "UNKNOWN"


func get_kingdom_name(kingdom: int) -> String:
	match kingdom:
		0:
			return "Blue"
		1:
			return "Red"
		2:
			return "Green"
		3:
			return "Yellow"
		_:
			return "UNKNOWN"


func get_time_of_day_name(time: int) -> String:
	match time:
		TimeOfDay.MORNING:
			return "MORNING"
		TimeOfDay.DAYTIME:
			return "DAYTIME"
		TimeOfDay.EVENING:
			return "EVENING"
		TimeOfDay.NIGHT:
			return "NIGHT"
		_:
			return "UNKNOWN"


## Advance to the next kingdom in rotation (Blue -> Red -> Green -> Yellow -> Blue).
## When Yellow finishes, increments turn number and cycles back to Blue.
## Time of day advances once per full turn (after all 4 kingdoms play).
func advance_kingdom() -> void:
	var old_kingdom: int = _current_kingdom

	# Advance to next kingdom
	_current_kingdom = (_current_kingdom + 1) % 4

	# If we cycled back to Blue (0), increment turn number and advance time
	if _current_kingdom == 0:
		_turn_number += 1
		_advance_time_of_day()

	# Emit signal
	kingdom_changed.emit(old_kingdom, _current_kingdom)


## Advance time of day (internal method called when turn completes).
## Cycles: MORNING -> DAYTIME -> EVENING -> NIGHT -> MORNING
func _advance_time_of_day() -> void:
	var old_time: int = _current_time_of_day

	# Advance to next time of day (cycles through 4 times: 0->1->2->3->0)
	_current_time_of_day = (_current_time_of_day + 1) % 4

	# Emit signal
	time_of_day_changed.emit(old_time, _current_time_of_day)


## Start a new turn for the specified kingdom.
## Resets has_acted flag on all monsters owned by this kingdom.
## @param kingdom: Kingdom index (0=Blue, 1=Red, 2=Green, 3=Yellow)
## @param monsters: Array of Monster instances to process
func start_kingdom_turn(kingdom: int, monsters: Array) -> void:
	# Reset has_acted flag for all monsters owned by this kingdom
	for monster in monsters:
		if monster.owner_index == kingdom:
			monster.has_acted = false

	# Emit signal
	kingdom_turn_started.emit(kingdom)


## End the current kingdom's turn and start the next kingdom's turn.
## Advances to next kingdom in rotation. When Yellow finishes, starts a new turn.
## Automatically calls start_kingdom_turn() for the new kingdom.
## @param monsters: Array of Monster instances to reset for the new kingdom
func end_kingdom_turn(monsters: Array) -> void:
	# Advance to next kingdom (handles turn increment and time advancement)
	advance_kingdom()

	# Start the new kingdom's turn
	start_kingdom_turn(_current_kingdom, monsters)


func get_turn_name(turn: int) -> String:
	match turn:
		TurnState.PLAYER_TURN:
			return "PLAYER_TURN"
		TurnState.ENEMY_TURN:
			return "ENEMY_TURN"
		TurnState.TURN_TRANSITION:
			return "TURN_TRANSITION"
		_:
			return "UNKNOWN"


func get_phase_name(phase: int) -> String:
	match phase:
		GamePhase.SETUP:
			return "SETUP"
		GamePhase.PLAYING:
			return "PLAYING"
		GamePhase.ENDED:
			return "ENDED"
		_:
			return "UNKNOWN"


func change_turn(new_turn: int) -> void:
	if not _can_change_turn_to(new_turn):
		push_warning("Invalid turn transition from %s to %s" % [
			get_turn_name(_current_turn),
			get_turn_name(new_turn)
		])
		return
	
	var old_turn: int = _current_turn
	_current_turn = new_turn
	turn_changed.emit(old_turn, new_turn)


func _can_change_turn_to(turn: int) -> bool:
	if turn == _current_turn:
		return true
	
	if not _valid_turn_transitions.has(_current_turn):
		return false
	
	return turn in _valid_turn_transitions[_current_turn]


func change_phase(new_phase: int) -> void:
	if not _can_change_phase_to(new_phase):
		push_warning("Invalid phase transition from %s to %s" % [
			get_phase_name(_current_phase),
			get_phase_name(new_phase)
		])
		return
	
	var old_phase: int = _current_phase
	_current_phase = new_phase
	phase_changed.emit(old_phase, new_phase)


func _can_change_phase_to(phase: int) -> bool:
	if phase == _current_phase:
		return true
	
	if not _valid_phase_transitions.has(_current_phase):
		return false
	
	return phase in _valid_phase_transitions[_current_phase]


func start_player_turn() -> void:
	if _current_turn == TurnState.PLAYER_TURN:
		return
	change_turn(TurnState.TURN_TRANSITION)
	change_turn(TurnState.PLAYER_TURN)


func start_enemy_turn() -> void:
	if _current_turn == TurnState.ENEMY_TURN:
		return
	change_turn(TurnState.TURN_TRANSITION)
	change_turn(TurnState.ENEMY_TURN)


func end_turn() -> void:
	if _current_turn == TurnState.PLAYER_TURN:
		start_enemy_turn()
	elif _current_turn == TurnState.ENEMY_TURN:
		start_player_turn()


func start_game() -> void:
	if _current_phase != GamePhase.SETUP:
		push_warning("Cannot start game from phase: %s" % get_phase_name(_current_phase))
		return
	change_phase(GamePhase.PLAYING)
	change_turn(TurnState.PLAYER_TURN)


func end_game() -> void:
	if _current_phase != GamePhase.PLAYING:
		push_warning("Cannot end game from phase: %s" % get_phase_name(_current_phase))
		return
	change_phase(GamePhase.ENDED)


func save_state() -> Dictionary:
	return {
		"state": _current_state,
		"turn": _current_turn,
		"phase": _current_phase,
		"version": 1,
	}


func load_state(data: Dictionary) -> bool:
	if not _validate_state_data(data):
		push_warning("Invalid state data format")
		return false
	
	var new_state: int = data["state"]
	var new_turn: int = data["turn"]
	var new_phase: int = data["phase"]
	
	if not _is_valid_state_value(new_state):
		push_warning("Invalid state value: %d" % new_state)
		return false
	
	if not _is_valid_turn_value(new_turn):
		push_warning("Invalid turn value: %d" % new_turn)
		return false
	
	if not _is_valid_phase_value(new_phase):
		push_warning("Invalid phase value: %d" % new_phase)
		return false
	
	var old_state: int = _current_state
	var old_turn: int = _current_turn
	var old_phase: int = _current_phase
	
	_current_state = new_state
	_current_turn = new_turn
	_current_phase = new_phase
	
	if old_state != new_state:
		state_changed.emit(old_state, new_state)
	
	if old_turn != new_turn:
		turn_changed.emit(old_turn, new_turn)
	
	if old_phase != new_phase:
		phase_changed.emit(old_phase, new_phase)
	
	return true


func _validate_state_data(data: Dictionary) -> bool:
	if not data is Dictionary:
		return false
	
	if not data.has_all(["state", "turn", "phase"]):
		return false
	
	for key in ["state", "turn", "phase"]:
		if not data[key] is int:
			return false
	
	return true


func _is_valid_state_value(value: int) -> bool:
	return value in [State.EXPLORING, State.ACTION_MENU, State.DIALOGUE, State.PAUSED]


func _is_valid_turn_value(value: int) -> bool:
	return value in [TurnState.PLAYER_TURN, TurnState.ENEMY_TURN, TurnState.TURN_TRANSITION]


func _is_valid_phase_value(value: int) -> bool:
	return value in [GamePhase.SETUP, GamePhase.PLAYING, GamePhase.ENDED]
