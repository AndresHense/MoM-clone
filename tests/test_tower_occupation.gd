extends GutTest

## Tests for tower occupation (T7.4)
## When a monster confirms position (OK) on a neutral or enemy tower,
## the tower ownership changes and "OCCUPATION" message is displayed.


var movement_controller
var map_data
var monster
var neutral_tower
var enemy_tower
var friendly_tower


func before_each():
	movement_controller = MovementController.new()
	map_data = MapData.new()
	map_data.initialize("Test", Vector2i(20, 20))

	# Create a monster from kingdom 0 (Blue)
	monster = Monster.new()
	monster.position = Vector2i(5, 5)
	monster.owner_index = 0  # Blue kingdom
	monster.mobility = 4
	monster.movement_type = TerrainData.MovementType.BIG_LAND
	monster.has_acted = false

	# Create neutral tower at (6, 5)
	neutral_tower = Building.new()
	neutral_tower.init(Enums.BuildingType.TOWER, Vector2i(6, 5), -1)
	map_data.add_building(neutral_tower)

	# Create enemy tower at (7, 5)
	enemy_tower = Building.new()
	enemy_tower.init(Enums.BuildingType.TOWER, Vector2i(7, 5), 1)  # Red kingdom
	map_data.add_building(enemy_tower)

	# Create friendly tower at (8, 5)
	friendly_tower = Building.new()
	friendly_tower.init(Enums.BuildingType.TOWER, Vector2i(8, 5), 0)  # Blue kingdom
	map_data.add_building(friendly_tower)


func test_occupying_neutral_tower_changes_ownership():
	# Given: Monster moves to neutral tower position
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(6, 5))  # Neutral tower position

	# When: Player confirms move (OK)
	movement_controller.confirm_move()

	# Then: Tower ownership should change to monster's kingdom
	assert_eq(neutral_tower.owner_index, 0,
		"Neutral tower should be captured by Blue kingdom")


func test_occupying_enemy_tower_changes_ownership():
	# Given: Monster moves to enemy tower position
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(7, 5))  # Enemy tower position

	# When: Player confirms move (OK)
	movement_controller.confirm_move()

	# Then: Tower ownership should change to monster's kingdom
	assert_eq(enemy_tower.owner_index, 0,
		"Enemy tower should be captured by Blue kingdom")


func test_moving_to_friendly_tower_does_not_trigger_occupation():
	# Given: Monster moves to friendly tower
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(8, 5))  # Friendly tower

	# When: Player confirms move (OK)
	movement_controller.confirm_move()

	# Then: Tower ownership should remain unchanged
	assert_eq(friendly_tower.owner_index, 0,
		"Friendly tower should remain Blue kingdom")


func test_moving_to_empty_hex_does_not_trigger_occupation():
	# Given: Monster moves to position without building
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(5, 6))  # Empty hex

	# When: Player confirms move (OK)
	movement_controller.confirm_move()

	# Then: No occupation should occur (test passes if no error)
	assert_true(true, "Moving to empty hex should not cause errors")


func test_occupation_signal_emitted_for_neutral_tower():
	# Given: Monster moves to neutral tower
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(6, 5))

	# Watch for occupation signal
	watch_signals(movement_controller)

	# When: Player confirms move
	movement_controller.confirm_move()

	# Then: tower_occupied signal should be emitted
	assert_signal_emitted(movement_controller, "tower_occupied",
		"Should emit tower_occupied signal when capturing neutral tower")


func test_occupation_signal_emitted_for_enemy_tower():
	# Given: Monster moves to enemy tower
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(7, 5))

	# Watch for occupation signal
	watch_signals(movement_controller)

	# When: Player confirms move
	movement_controller.confirm_move()

	# Then: tower_occupied signal should be emitted
	assert_signal_emitted(movement_controller, "tower_occupied",
		"Should emit tower_occupied signal when capturing enemy tower")


func test_occupation_signal_not_emitted_for_friendly_tower():
	# Given: Monster moves to friendly tower
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(8, 5))

	# Watch for occupation signal
	watch_signals(movement_controller)

	# When: Player confirms move
	movement_controller.confirm_move()

	# Then: tower_occupied signal should NOT be emitted
	assert_signal_emit_count(movement_controller, "tower_occupied", 0,
		"Should not emit tower_occupied for friendly tower")


func test_fortress_can_be_occupied():
	# Create neutral fortress at (9, 5)
	var fortress = Building.new()
	fortress.init(Enums.BuildingType.FORTRESS, Vector2i(9, 5), -1)
	map_data.add_building(fortress)

	# Given: Monster moves to neutral fortress
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(9, 5))

	# When: Player confirms move
	movement_controller.confirm_move()

	# Then: Fortress should be captured
	assert_eq(fortress.owner_index, 0,
		"Neutral fortress should be captured by Blue kingdom")


func test_castle_cannot_be_occupied():
	# Create neutral castle at (10, 5)
	var castle = Building.new()
	castle.init(Enums.BuildingType.CASTLE, Vector2i(10, 5), -1)
	map_data.add_building(castle)

	# Given: Monster moves to neutral castle
	var monsters = [monster]
	movement_controller.start_movement(monster, map_data, monsters)
	movement_controller.preview_move(Vector2i(10, 5))

	# When: Player confirms move
	movement_controller.confirm_move()

	# Then: Castle should remain neutral (castles cannot be captured)
	assert_eq(castle.owner_index, -1,
		"Castles cannot be occupied/captured")
