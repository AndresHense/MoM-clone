extends GutTest

## Tests for Building: castle, fortress, and tower entities with ownership.


# T2.6 — Building class existence

func test_building_class_exists() -> void:
	var building := Building.new()
	assert_not_null(building, "Building class should exist")


# T2.6 — Building creation

func test_create_castle() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.CASTLE, Vector2i(5, 10), 0)

	assert_eq(building.building_type, Enums.BuildingType.CASTLE, "Building type should be CASTLE")
	assert_eq(building.position, Vector2i(5, 10), "Position should be set correctly")
	assert_eq(building.owner_index, 0, "Owner should be kingdom 0 (Blue)")


func test_create_fortress() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.FORTRESS, Vector2i(3, 7), 1)

	assert_eq(building.building_type, Enums.BuildingType.FORTRESS, "Building type should be FORTRESS")
	assert_eq(building.position, Vector2i(3, 7), "Position should be set correctly")
	assert_eq(building.owner_index, 1, "Owner should be kingdom 1 (Red)")


func test_create_tower() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.TOWER, Vector2i(8, 2), 2)

	assert_eq(building.building_type, Enums.BuildingType.TOWER, "Building type should be TOWER")
	assert_eq(building.position, Vector2i(8, 2), "Position should be set correctly")
	assert_eq(building.owner_index, 2, "Owner should be kingdom 2 (Green)")


# T2.6 — Neutral state

func test_create_neutral_tower() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.TOWER, Vector2i(10, 10), -1)

	assert_eq(building.owner_index, -1, "Neutral tower should have owner -1")
	assert_true(building.is_neutral(), "Building should be neutral")


func test_create_neutral_fortress() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.FORTRESS, Vector2i(5, 5), -1)

	assert_eq(building.owner_index, -1, "Neutral fortress should have owner -1")
	assert_true(building.is_neutral(), "Building should be neutral")


func test_owned_building_is_not_neutral() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.CASTLE, Vector2i(0, 0), 0)

	assert_false(building.is_neutral(), "Owned building should not be neutral")


# T2.6 — Ownership change

func test_change_ownership_from_neutral() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.TOWER, Vector2i(7, 7), -1)

	assert_eq(building.owner_index, -1, "Should start neutral")

	building.set_owner(0)
	assert_eq(building.owner_index, 0, "Owner should change to kingdom 0")
	assert_false(building.is_neutral(), "Should no longer be neutral")


func test_change_ownership_between_kingdoms() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.TOWER, Vector2i(4, 4), 1)

	assert_eq(building.owner_index, 1, "Should start with kingdom 1")

	building.set_owner(2)
	assert_eq(building.owner_index, 2, "Owner should change to kingdom 2")


func test_change_ownership_to_neutral() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.TOWER, Vector2i(3, 3), 0)

	assert_eq(building.owner_index, 0, "Should start with kingdom 0")

	building.set_owner(-1)
	assert_eq(building.owner_index, -1, "Owner should change to neutral (-1)")
	assert_true(building.is_neutral(), "Should be neutral")


# T2.6 — Building type verification

func test_all_building_types_can_be_created() -> void:
	var castle := Building.new()
	castle.init(Enums.BuildingType.CASTLE, Vector2i(0, 0), 0)
	assert_eq(castle.building_type, Enums.BuildingType.CASTLE, "CASTLE should be creatable")

	var fortress := Building.new()
	fortress.init(Enums.BuildingType.FORTRESS, Vector2i(1, 1), 0)
	assert_eq(fortress.building_type, Enums.BuildingType.FORTRESS, "FORTRESS should be creatable")

	var tower := Building.new()
	tower.init(Enums.BuildingType.TOWER, Vector2i(2, 2), 0)
	assert_eq(tower.building_type, Enums.BuildingType.TOWER, "TOWER should be creatable")


# T2.6 — Position handling

func test_position_can_be_updated() -> void:
	var building := Building.new()
	building.init(Enums.BuildingType.TOWER, Vector2i(5, 5), 0)

	assert_eq(building.position, Vector2i(5, 5), "Initial position should be (5, 5)")

	building.position = Vector2i(10, 15)
	assert_eq(building.position, Vector2i(10, 15), "Position should be updatable to (10, 15)")
