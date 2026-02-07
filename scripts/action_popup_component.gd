extends CanvasLayer
class_name ActionPopupComponent

var buttons: Array = []
@export var blocked_sound: AudioStreamPlayer

var current_focus_index: int = 0  # Starts at 0 (Summon)
var disabled_buttons: Array = [false, false, false, false, false, false]  # Configurable from outside

signal popup_opened(sub_popup_type: String)  # To open sub-popups
signal turn_ended()  # For END

func _ready() -> void:
	buttons = [
		$Background/Panel/GridContainer/SummonButton,
		$Background/Panel/GridContainer/TableButton,
		$Background/Panel/GridContainer/MagicButton,
		$Background/Panel/GridContainer/SetUpButton,
		$Background/Panel/GridContainer/ForceButton,
		$Background/Panel/GridContainer/EndButton
	]
	blocked_sound = $BlockedSound if has_node("BlockedSound") else null

func open(disabled_config: Array = []) -> void:
	if disabled_config.size() == buttons.size():
		for i in range(disabled_config.size()):
			if not disabled_config[i] is bool:
				push_warning("Disabled config must be bools – ignoring.")
				return
		disabled_buttons = disabled_config
	for i in range(buttons.size()):
		buttons[i].disabled = disabled_buttons[i]
	visible = true
	current_focus_index = 0  # Always starts at SUMMON
	_update_focus()

func close() -> void:
	visible = false

func _handle_ui_down() -> void:
	var cols := 2
	var total := buttons.size()
	var row := int(current_focus_index / cols)
	var rows := int( (total + cols - 1) / cols )
	
	if row < rows - 1 and current_focus_index + cols < total:
		current_focus_index += cols
		_update_focus()

func _handle_ui_up() -> void:
	var cols := 2
	var row := int(current_focus_index / cols)
	
	if row > 0:
		current_focus_index -= cols
		_update_focus()

func _handle_ui_left() -> void:
	var col := current_focus_index % 2
	
	if col > 0:
		current_focus_index -= 1
		_update_focus()

func _handle_ui_right() -> void:
	var cols := 2
	var total := buttons.size()
	var col := current_focus_index % cols
	
	if col < cols - 1 and current_focus_index + 1 < total:
		current_focus_index += 1
		_update_focus()

func _input(event: InputEvent) -> void:
	if not visible: return

	if event.is_action_pressed("ui_left"):
		_handle_ui_left()
		if get_tree() != null and get_tree().root != null:
			get_tree().root.set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_handle_ui_right()
		if get_tree() != null and get_tree().root != null:
			get_tree().root.set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_handle_ui_up()
		if get_tree() != null and get_tree().root != null:
			get_tree().root.set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_handle_ui_down()
		if get_tree() != null and get_tree().root != null:
			get_tree().root.set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):  # Enter
		if buttons[current_focus_index].disabled:
			if blocked_sound != null:
				blocked_sound.play()
		else:
			var button_text = buttons[current_focus_index].text.to_lower().replace(" ", "_")
			close()
			popup_opened.emit(button_text)  # E.g. "summon"
			if button_text == "end":
				turn_ended.emit()
		if get_tree() != null and get_tree().root != null:
			get_tree().root.set_input_as_handled()

func _update_focus() -> void:
	buttons[current_focus_index].grab_focus()
