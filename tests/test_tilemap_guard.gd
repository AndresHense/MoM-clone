extends GutTest





func test_check_castle_tile_returns_false_when_empty() -> void:
	var n = Node2D.new()
	n.set_script(preload("res://node_2d.gd"))
	# Replace dependencies with proper typed MovementComponent
	var mv = MovementComponent.new()
	mv.player_coord = Vector2i.ZERO
	n.movement_comp = mv
	var fake_tilemap = preload("res://tests/fake_tilemap.gd").new(true, Vector2i(0,0), null)
	n.tilemap = fake_tilemap
	assert_eq(n._check_castle_tile(), false)


func test_check_castle_tile_returns_false_when_atlas_mismatch() -> void:
	var n = Node2D.new()
	n.set_script(preload("res://node_2d.gd"))
	# Setup
	var mv = MovementComponent.new()
	mv.player_coord = Vector2i.ZERO
	n.movement_comp = mv
	var fake_tilemap = preload("res://tests/fake_tilemap.gd").new(false, Vector2i(0,0), false)
	n.tilemap = fake_tilemap
	# castle_atlas_coords in node_2d.gd is (3,2) so mismatch
	assert_eq(n._check_castle_tile(), false)


func test_check_castle_tile_returns_true_when_castle() -> void:
	var n = Node2D.new()
	n.set_script(preload("res://node_2d.gd"))
	# Setup
	var mv = MovementComponent.new()
	mv.player_coord = Vector2i.ZERO
	n.movement_comp = mv
	var fake_tilemap = preload("res://tests/fake_tilemap.gd").new(false, Vector2i(3,2), true)
	n.tilemap = fake_tilemap
	assert_eq(n._check_castle_tile(), true)
