extends GutTest

class FakeButton:
	var disabled: bool = false
	var text: String = ""
	
	func grab_focus() -> void:
		pass

# Test de la lógica de navegación directamente
func test_down_from_summon_moves_exactly_to_magic() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 0  # SUMMON
	
	# Verify starting position
	assert_eq(popup.current_focus_index, 0, "Start at index 0 (SUMMON)")
	
	# Move down
	popup._handle_ui_down()
	
	# Should be at index 2, NOT index 4
	assert_eq(popup.current_focus_index, 2, "After down, should be at index 2 (MAGIC), NOT 4")
	assert_true(popup.current_focus_index == 2, "Index must be exactly 2")
	assert_false(popup.current_focus_index == 4, "Index should NOT be 4")


func test_down_from_magic_moves_exactly_to_force() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 2  # MAGIC
	
	# Verify starting position
	assert_eq(popup.current_focus_index, 2, "Start at index 2 (MAGIC)")
	
	# Move down
	popup._handle_ui_down()
	
	# Should be at index 4, NOT stay at 2
	assert_eq(popup.current_focus_index, 4, "After down, should be at index 4 (FORCE)")
	assert_true(popup.current_focus_index == 4, "Index must be exactly 4")


func test_down_from_force_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 4  # FORCE
	
	# Move down
	popup._handle_ui_down()
	
	# Should still be at 4 (bottom row, no more rows below)
	assert_eq(popup.current_focus_index, 4, "After down at FORCE, should stay at 4")


func test_down_from_end_does_not_move() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 5  # END
	
	# Move down
	popup._handle_ui_down()
	
	# Should still be at 5 (last button)
	assert_eq(popup.current_focus_index, 5, "After down at END, should stay at 5")


# Test row/column calculations
func test_row_calculation_for_each_index() -> void:
	var indices_and_expected_rows = [
		[0, 0],  # SUMMON -> row 0
		[1, 0],  # TABLE -> row 0
		[2, 1],  # MAGIC -> row 1
		[3, 1],  # SET UP -> row 1
		[4, 2],  # FORCE -> row 2
		[5, 2],  # END -> row 2
	]
	
	for pair in indices_and_expected_rows:
		var index = pair[0]
		var expected_row = pair[1]
		var cols = 2
		var actual_row = int(index / cols)
		assert_eq(actual_row, expected_row, "Index %d should be in row %d" % [index, expected_row])


func test_up_from_magic_goes_to_summon() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 2  # MAGIC
	
	popup._handle_ui_up()
	
	assert_eq(popup.current_focus_index, 0, "Up from MAGIC (2) should go to SUMMON (0)")


func test_up_from_force_goes_to_magic() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 4  # FORCE
	
	popup._handle_ui_up()
	
	assert_eq(popup.current_focus_index, 2, "Up from FORCE (4) should go to MAGIC (2)")


func test_left_from_table_goes_to_summon() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 1  # TABLE
	
	popup._handle_ui_left()
	
	assert_eq(popup.current_focus_index, 0, "Left from TABLE (1) should go to SUMMON (0)")


func test_right_from_summon_goes_to_table() -> void:
	var popup = ActionPopupComponent.new()
	popup.buttons = [
		FakeButton.new(),  # 0: SUMMON
		FakeButton.new(),  # 1: TABLE
		FakeButton.new(),  # 2: MAGIC
		FakeButton.new(),  # 3: SET UP
		FakeButton.new(),  # 4: FORCE
		FakeButton.new(),  # 5: END
	]
	
	for i in popup.buttons.size():
		popup.buttons[i].text = ["SUMMON", "TABLE", "MAGIC", "SET UP", "FORCE", "END"][i]
	
	popup.visible = true
	popup.current_focus_index = 0  # SUMMON
	
	popup._handle_ui_right()
	
	assert_eq(popup.current_focus_index, 1, "Right from SUMMON (0) should go to TABLE (1)")
