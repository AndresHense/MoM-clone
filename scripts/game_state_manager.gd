extends Node
class_name GameStateManager

## Manages the game state machine for a hex-based strategy game.
## Controls state transitions and validates which transitions are allowed.

signal state_changed(old_state: int, new_state: int)

enum State {
	EXPLORING,
	ACTION_MENU,
	DIALOGUE,
	PAUSED,
}

var _current_state: int = State.EXPLORING

var _valid_transitions: Dictionary = {
	State.EXPLORING: [State.ACTION_MENU, State.DIALOGUE, State.PAUSED],
	State.ACTION_MENU: [State.EXPLORING, State.DIALOGUE, State.PAUSED],
	State.DIALOGUE: [State.EXPLORING, State.PAUSED],
	State.PAUSED: [State.EXPLORING],
}


func _ready() -> void:
	pass


func get_current_state() -> int:
	return _current_state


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
