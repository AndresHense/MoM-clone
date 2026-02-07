extends GutTest

class FakeButton:
	var disabled: bool = false
	var text: String = ""
	
	func grab_focus() -> void:
		pass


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
