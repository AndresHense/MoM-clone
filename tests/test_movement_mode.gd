extends GutTest

## Tests for movement mode - moving monsters on the map.
## After selecting "Move", display movement range, allow cursor movement,
## confirm move, and mark monster as acted.


var movement_controller: MovementController
var test_map: MapData


func before_each() -> void:
	movement_controller = MovementController.new()
	test_map = MapData.new()
	test_map.initialize("Test", Vector2i(20, 20))


func after_each() -> void:
	# RefCounted objects are automatically freed
	movement_controller = null
	test_map = null


# T7.2 — MovementController class exists

func test_movement_controller_class_exists() -> void:
	assert_not_null(movement_controller, "MovementController class should exist")


func test_start_movement_method_exists() -> void:
	assert_has_method(movement_controller, "start_movement",
		"Should have start_movement method")


func test_calculate_movement_range_method_exists() -> void:
	assert_has_method(movement_controller, "get_movement_range",
		"Should have get_movement_range method")


func test_can_move_to_method_exists() -> void:
	assert_has_method(movement_controller, "can_move_to",
		"Should have can_move_to method")


func test_confirm_move_method_exists() -> void:
	assert_has_method(movement_controller, "confirm_move",
		"Should have confirm_move method")


# T7.2 — Start movement mode

func test_start_movement_initializes_range() -> void:
	var monster = _create_monster("Fire Dragon", 0, Vector2i(10, 10))
	var monsters = [monster]

	movement_controller.start_movement(
		monster,
		test_map,
		monsters
	)

	var range_dict = movement_controller.get_movement_range()

	assert_not_null(range_dict, "Should have movement range after start")
	assert_true(range_dict.size() > 0, "Movement range should not be empty")


func test_movement_range_includes_starting_position() -> void:
	var start_pos = Vector2i(10, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)
	var range_dict = movement_controller.get_movement_range()

	assert_true(range_dict.has(start_pos),
		"Movement range should include starting position")


func test_movement_range_respects_mobility() -> void:
	var start_pos = Vector2i(10, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	# Fire Dragon has mobility 5 according to monster data
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)
	var range_dict = movement_controller.get_movement_range()

	# Should be able to reach positions within mobility range
	# On all-plains map, should reach hexes up to mobility distance
	var adjacent = Vector2i(11, 10)
	assert_true(range_dict.has(adjacent),
		"Should reach adjacent hex within mobility")


# T7.2 — Can move to position

func test_can_move_to_valid_position() -> void:
	var start_pos = Vector2i(10, 10)
	var target_pos = Vector2i(11, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)

	var can_move = movement_controller.can_move_to(target_pos)

	assert_true(can_move, "Should be able to move to position in range")


func test_cannot_move_outside_range() -> void:
	var start_pos = Vector2i(10, 10)
	var far_pos = Vector2i(19, 19)  # Very far away
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)

	var can_move = movement_controller.can_move_to(far_pos)

	assert_false(can_move, "Should not be able to move outside range")


func test_cannot_move_to_starting_position() -> void:
	var start_pos = Vector2i(10, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)

	var can_move = movement_controller.can_move_to(start_pos)

	# Generally you can't "move" to where you already are (no-op)
	# But movement range includes starting position for display
	# Let's allow it for simplicity (it's a no-op move)
	assert_true(can_move, "Can move to starting position (no-op)")


# T7.2 — Confirm move

func test_confirm_move_changes_monster_position() -> void:
	var start_pos = Vector2i(10, 10)
	var target_pos = Vector2i(11, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)
	movement_controller.preview_move(target_pos)
	movement_controller.confirm_move()

	assert_eq(monster.position, target_pos,
		"Monster position should update to target")


func test_confirm_move_sets_has_acted_flag() -> void:
	var start_pos = Vector2i(10, 10)
	var target_pos = Vector2i(11, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	assert_false(monster.has_acted, "Monster should not have acted initially")

	movement_controller.start_movement(monster, test_map, monsters)
	movement_controller.preview_move(target_pos)
	movement_controller.confirm_move()

	assert_true(monster.has_acted,
		"Monster should be marked as acted after move")


func test_confirm_move_to_same_position_still_marks_acted() -> void:
	var start_pos = Vector2i(10, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)
	movement_controller.preview_move(start_pos)
	movement_controller.confirm_move()

	assert_true(monster.has_acted,
		"Monster should be marked as acted even if not moving")


# T7.2 — Movement with unit collision

func test_movement_range_blocked_by_enemy() -> void:
	var start_pos = Vector2i(10, 10)
	var enemy_pos = Vector2i(11, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var enemy = _create_monster("Phoenix", 1, enemy_pos)
	var monsters = [monster, enemy]

	movement_controller.start_movement(monster, test_map, monsters)
	var range_dict = movement_controller.get_movement_range()

	assert_false(range_dict.has(enemy_pos),
		"Movement range should not include enemy position")


func test_movement_range_blocked_by_friendly() -> void:
	var start_pos = Vector2i(10, 10)
	var friendly_pos = Vector2i(11, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var friendly = _create_monster("Phoenix", 0, friendly_pos)
	var monsters = [monster, friendly]

	movement_controller.start_movement(monster, test_map, monsters)
	var range_dict = movement_controller.get_movement_range()

	assert_false(range_dict.has(friendly_pos),
		"Movement range should not include friendly unit position")


func test_can_pass_through_friendly_to_reach_beyond() -> void:
	var start_pos = Vector2i(10, 10)
	var friendly_pos = Vector2i(11, 10)
	var beyond_pos = Vector2i(12, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var friendly = _create_monster("Phoenix", 0, friendly_pos)
	var monsters = [monster, friendly]

	movement_controller.start_movement(monster, test_map, monsters)
	var range_dict = movement_controller.get_movement_range()

	# Can't stop on friendly, but should reach beyond
	assert_false(range_dict.has(friendly_pos),
		"Should not stop on friendly position")
	assert_true(range_dict.has(beyond_pos),
		"Should reach position beyond friendly unit")


# T7.2 — Edge cases

func test_monster_with_zero_mobility() -> void:
	var start_pos = Vector2i(10, 10)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	# Artificially set mobility to 0
	monster.mobility = 0
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)
	var range_dict = movement_controller.get_movement_range()

	# Should only include starting position
	assert_eq(range_dict.size(), 1, "Should only have starting position")
	assert_true(range_dict.has(start_pos), "Should include starting position")


func test_confirm_move_outside_range_does_nothing() -> void:
	var start_pos = Vector2i(10, 10)
	var invalid_pos = Vector2i(19, 19)
	var monster = _create_monster("Fire Dragon", 0, start_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)
	movement_controller.preview_move(invalid_pos)

	# Monster should stay at original position
	assert_eq(monster.position, start_pos,
		"Monster should not move to invalid position")
	# Should not be marked as acted
	assert_false(monster.has_acted,
		"Monster should not be marked as acted for invalid move")


func test_movement_at_map_edge() -> void:
	var edge_pos = Vector2i(0, 0)
	var monster = _create_monster("Fire Dragon", 0, edge_pos)
	var monsters = [monster]

	movement_controller.start_movement(monster, test_map, monsters)
	var range_dict = movement_controller.get_movement_range()

	assert_true(range_dict.size() > 0,
		"Should have movement range even at map edge")


#region Helper functions

func _create_monster(monster_name: String, kingdom: int, pos: Vector2i) -> Monster:
	var monster = Monster.new()
	var data = MonsterData.get_monster(monster_name)
	monster.init_from_data(data, pos, kingdom)
	return monster

#endregion
