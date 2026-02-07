extends GutTest

class FakeButton:
	var disabled: bool = false
	var text: String = ""
	
	func grab_focus() -> void:
		pass


class FakeButtonDisabled:
	var disabled: bool = true
	var text: String = "SUMMON"
	func grab_focus() -> void:
		pass


class FakeSound:
	var played: bool = false
	func play() -> void:
		played = true


class FakeButtonEnabled:
	var disabled: bool = false
	var text: String = "END"
	func grab_focus() -> void:
		pass


class Listener:
	var last_opened: String = ""
	var turn: bool = false
	func on_popup_opened(s: String) -> void:
		last_opened = s
	func on_turn_ended() -> void:
		turn = true


func test_popup_starts_with_summon_focused() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON
		FakeButton.new(),  # TABLE
		FakeButton.new(),  # MAGIC
		FakeButton.new(),  # SET UP
		FakeButton.new(),  # FORCE
		FakeButton.new(),  # END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	
	assert_eq(popup.current_focus_index, 0, "Should start at SUMMON (index 0)")


func test_ui_down_from_summon_goes_to_magic() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 0  # Start at SUMMON
	
	popup._handle_ui_down()
	
	assert_eq(popup.current_focus_index, 2, "ui_down from SUMMON should go to MAGIC (index 2)")


func test_ui_down_from_magic_goes_to_force() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 2  # Start at MAGIC
	
	popup._handle_ui_down()
	
	assert_eq(popup.current_focus_index, 4, "ui_down from MAGIC should go to FORCE (index 4)")


func test_ui_left_from_summon_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	
	popup._handle_ui_left()
	
	assert_eq(popup.current_focus_index, 0, "ui_left from SUMMON should not move (stay at 0)")


func test_ui_left_from_magic_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 2  # Start at MAGIC
	
	popup._handle_ui_left()
	
	assert_eq(popup.current_focus_index, 2, "ui_left from MAGIC should not move (stay at 2)")


func test_ui_left_from_force_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 4  # Start at FORCE
	
	popup._handle_ui_left()
	
	assert_eq(popup.current_focus_index, 4, "ui_left from FORCE should not move (stay at 4)")


func test_ui_right_from_table_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 1  # Start at TABLE
	
	popup._handle_ui_right()
	
	assert_eq(popup.current_focus_index, 1, "ui_right from TABLE should not move (stay at 1)")


func test_ui_right_from_setup_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 3  # Start at SET UP
	
	popup._handle_ui_right()
	
	assert_eq(popup.current_focus_index, 3, "ui_right from SET UP should not move (stay at 3)")


func test_ui_right_from_end_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 5  # Start at END
	
	popup._handle_ui_right()
	
	assert_eq(popup.current_focus_index, 5, "ui_right from END should not move (stay at 5)")


func test_ui_up_from_summon_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	
	popup._handle_ui_up()
	
	assert_eq(popup.current_focus_index, 0, "ui_up from SUMMON should not move (stay at 0)")


func test_ui_up_from_table_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 1  # Start at TABLE
	
	popup._handle_ui_up()
	
	assert_eq(popup.current_focus_index, 1, "ui_up from TABLE should not move (stay at 1)")


func test_ui_down_from_force_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 4  # Start at FORCE
	
	popup._handle_ui_down()
	
	assert_eq(popup.current_focus_index, 4, "ui_down from FORCE should not move (stay at 4)")


func test_ui_down_from_end_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # SUMMON (0)
		FakeButton.new(),  # TABLE (1)
		FakeButton.new(),  # MAGIC (2)
		FakeButton.new(),  # SET UP (3)
		FakeButton.new(),  # FORCE (4)
		FakeButton.new(),  # END (5)
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = false
	popup.open()
	popup.current_focus_index = 5  # Start at END
	
	popup._handle_ui_down()
	
	assert_eq(popup.current_focus_index, 5, "ui_down from END should not move (stay at 5)")


func test_accept_on_disabled_does_not_crash_when_no_sound() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
	]

	popup.visible = true
	popup.current_focus_index = 0

	var ev = InputEventAction.new()
	ev.action = "ui_accept"
	ev.pressed = true

	# No blocked_sound assigned (null) — should not raise
	popup._input(ev)

	assert_true(popup.visible, "Popup should remain visible when pressing accept on disabled button")


func test_accept_on_disabled_plays_blocked_sound_if_present() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
		FakeButtonDisabled.new(),
	]

	var fs = FakeSound.new()
	popup.blocked_sound = fs
	popup.visible = true
	popup.current_focus_index = 0

	var ev2 = InputEventAction.new()
	ev2.action = "ui_accept"
	ev2.pressed = true

	popup._input(ev2)

	assert_true(popup.blocked_sound.played, "Blocked sound should be played when pressing accept on disabled button")


func test_accept_on_enabled_emits_popup_and_turn_end_for_end_button() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButtonEnabled.new(),
		FakeButtonEnabled.new(),
		FakeButtonEnabled.new(),
		FakeButtonEnabled.new(),
		FakeButtonEnabled.new(),
		FakeButtonEnabled.new(),
	]

	var listener = Listener.new()
	popup.popup_opened.connect(listener.on_popup_opened)
	popup.turn_ended.connect(listener.on_turn_ended)

	popup.visible = true
	popup.current_focus_index = 0

	var ev3 = InputEventAction.new()
	ev3.action = "ui_accept"
	ev3.pressed = true

	popup._input(ev3)

	assert_false(popup.visible, "Popup should close when enabled button pressed")
	assert_eq(listener.last_opened, "end", "popup_opened should emit 'end'")
	assert_true(listener.turn, "turn_ended should be emitted for END")
