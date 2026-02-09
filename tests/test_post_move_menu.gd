extends GutTest

## Tests for post-move context menu (T7.3)
## After player moves a monster, a menu appears with options:
## - OK (always): confirm position
## - Fight (if adjacent enemy): select target to attack
## - Return (always): undo move


var movement_controller
var map_data
var monster
var enemy


func before_each():
	movement_controller = MovementController.new()
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(20, 20))

	# Create a test monster at (5, 5)
	monster = Monster.new()
	monster.position = Vector2i(5, 5)
	monster.owner_index = 0  # Kingdom 0
	monster.mobility = 4
	monster.movement_type = TerrainData.MovementType.BIG_LAND
	monster.has_acted = false

	# Create an enemy at (6, 5) - adjacent to (5, 5)
	enemy = Monster.new()
	enemy.position = Vector2i(6, 5)
	enemy.owner_index = 1  # Kingdom 1 (enemy)
	enemy.mobility = 4
	enemy.movement_type = TerrainData.MovementType.BIG_LAND
	enemy.has_acted = false


func test_post_move_menu_without_adjacent_enemy():
	# Given: Monster with no adjacent enemies
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)

	# When: Preview move to (5, 6) - no enemies nearby
	movement_controller.preview_move(Vector2i(5, 6))

	# Then: Menu should have only "OK"
	var options = movement_controller.get_post_move_menu_options()
	assert_true(options.has("OK"))
	assert_false(options.has("Fight"))
	assert_true(options.has("Return"))


func test_post_move_menu_with_adjacent_enemy():
	# Given: Monster moves adjacent to enemy
	var monsters = [monster, enemy]
	movement_controller.start_movement(monster, map_data, monsters)

	# When: Preview move to (5, 6) - now adjacent to enemy at (6, 5)
	# In even-q coordinates, (5,6) is adjacent to (6,5)
	movement_controller.preview_move(Vector2i(5, 6))

	# Then: Menu should have "OK", "Fight", and "Return"
	var options = movement_controller.get_post_move_menu_options()
	assert_true(options.has("OK"))
	assert_true(options.has("Fight"))
	assert_true(options.has("Return"))


func test_confirm_move_marks_monster_as_acted():
	# Given: Monster previews a move
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	var original_pos = monster.position
	movement_controller.preview_move(Vector2i(5, 6))

	# When: Player selects "OK" to confirm
	movement_controller.confirm_move()

	# Then: Monster should be at new position and marked as acted
	assert_eq(monster.position, Vector2i(5, 6))
	assert_true(monster.has_acted)


func test_return_undoes_move():
	# Given: Monster previews a move
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	var original_pos = monster.position  # (5, 5)
	movement_controller.preview_move(Vector2i(5, 6))

	# Verify monster moved temporarily
	assert_eq(monster.position, Vector2i(5, 6))

	# When: Player selects "Return"
	movement_controller.return_to_previous_position()

	# Then: Monster should be back at original position, NOT marked as acted
	assert_eq(monster.position, original_pos)
	assert_false(monster.has_acted)


func test_preview_move_updates_position_temporarily():
	# Given: Movement mode started
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	var original_pos = monster.position

	# When: Preview move to valid position
	movement_controller.preview_move(Vector2i(5, 6))

	# Then: Monster position should update immediately (temporary)
	assert_eq(monster.position, Vector2i(5, 6))
	assert_false(monster.has_acted)  # Not yet acted


func test_preview_move_to_invalid_position_does_nothing():
	# Given: Movement mode started
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	var original_pos = monster.position

	# When: Try to preview move to invalid position (out of range)
	movement_controller.preview_move(Vector2i(20, 20))

	# Then: Monster should stay at original position
	assert_eq(monster.position, original_pos)


func test_confirm_without_preview_does_nothing():
	# Given: Movement mode started but no preview
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	var original_pos = monster.position

	# When: Try to confirm without previewing
	movement_controller.confirm_move()

	# Then: Monster should stay at original position and not be marked as acted
	assert_eq(monster.position, original_pos)
	assert_false(monster.has_acted)
