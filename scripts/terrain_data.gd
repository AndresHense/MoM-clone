class_name TerrainData

## Static data for all terrain and movement type combinations.
## Provides movement costs and defense ratings for pathfinding and combat.


enum TerrainType {
	CASTLE,
	FORTRESS,
	TOWER,
	PLAIN,
	FOREST,
	RIVER,
	OCEAN,
	DESERT,
	ROCKY_TRACTS,
	MOUNTAINS,
	VOLCANOES,
	SWAMP,
	TUNDRA,
}


enum MovementType {
	HIGH_SKY,
	SKY,
	FIERY_SKY,
	LOW_SKY,
	BIG_OCEAN,
	SMALL_OCEAN,
	BIG_LAND,
	SMALL_LAND,
	FIERY_LAND,
	DUNE,
	BIG_TUNDRA,
	SMALL_TUNDRA,
}


## Movement cost lookup: [TerrainType][MovementType] -> cost, -1 = impassable.
## NOTE: Costs inferred from game logic; manual pages 23-24 not digitized.
static var _costs: Dictionary = {}

## Defense rating lookup: [TerrainType][MovementType] -> defense %, -1 = impassable.
## Source: manual pages 25-26.
static var _defense: Dictionary = {}


static func _static_init() -> void:
	_build_costs()
	_build_defense()


## Returns the movement point cost to enter the given terrain for a movement type.
## Returns -1 if the combination is impassable.
static func get_movement_cost(
		terrain: TerrainType, movement_type: MovementType) -> int:
	return _costs[terrain][movement_type]


## Returns the defense percentage (0-100) for the given terrain and movement type.
## Returns -1 if the combination is impassable.
static func get_defense_rating(
		terrain: TerrainType, movement_type: MovementType) -> int:
	return _defense[terrain][movement_type]


## Returns true if a unit with the given movement type can enter the terrain.
static func is_passable(terrain: TerrainType, movement_type: MovementType) -> bool:
	return get_movement_cost(terrain, movement_type) != -1


#region Private table builders

static func _build_costs() -> void:
	# -1 = impassable. Costs: 1=easy, 2=moderate, 3=difficult.
	# Columns: HIGH_SKY, SKY, FIERY_SKY, LOW_SKY, BIG_OCEAN, SMALL_OCEAN,
	#          BIG_LAND, SMALL_LAND, FIERY_LAND, DUNE, BIG_TUNDRA, SMALL_TUNDRA
	const I := -1
	var rows := {
		TerrainType.CASTLE:       [1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1],
		TerrainType.FORTRESS:     [1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1],
		TerrainType.TOWER:        [1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1],
		TerrainType.PLAIN:        [1, 1, 1, 1, 3, 3, 1, 1, 1, 1, 2, 2],
		TerrainType.FOREST:       [1, 1, 1, 2, 3, 3, 2, 2, 2, 2, 2, 2],
		TerrainType.RIVER:        [1, 1, 1, 1, 2, 1, I, 3, 3, 2, I, 1],
		TerrainType.OCEAN:        [1, 1, 1, 1, 1, 2, I, I, I, I, I, I],
		TerrainType.DESERT:       [1, 1, 1, 1, 3, 3, 2, 2, 2, 1, 3, 2],
		TerrainType.ROCKY_TRACTS: [1, 1, 1, 1, I, I, 3, 2, 2, 2, 2, 2],
		TerrainType.MOUNTAINS:    [1, 1, 1, 1, I, I, 3, 3, 2, 3, 2, 2],
		TerrainType.VOLCANOES:    [1, 1, 1, I, I, I, I, I, 1, I, I, 3],
		TerrainType.SWAMP:        [1, I, 1, I, I, I, 3, 3, 2, 2, 3, 3],
		TerrainType.TUNDRA:       [1, 1, 1, 1, 2, 1, 2, 2, 3, 3, 1, 1],
	}
	for terrain in rows:
		var v: Array = rows[terrain]
		_costs[terrain] = {
			MovementType.HIGH_SKY: v[0],
			MovementType.SKY: v[1],
			MovementType.FIERY_SKY: v[2],
			MovementType.LOW_SKY: v[3],
			MovementType.BIG_OCEAN: v[4],
			MovementType.SMALL_OCEAN: v[5],
			MovementType.BIG_LAND: v[6],
			MovementType.SMALL_LAND: v[7],
			MovementType.FIERY_LAND: v[8],
			MovementType.DUNE: v[9],
			MovementType.BIG_TUNDRA: v[10],
			MovementType.SMALL_TUNDRA: v[11],
		}


static func _build_defense() -> void:
	# Defense percentages from manual pages 25-26. -1 = impassable.
	# Columns: HIGH_SKY, SKY, FIERY_SKY, LOW_SKY, BIG_OCEAN, SMALL_OCEAN,
	#          BIG_LAND, SMALL_LAND, FIERY_LAND, DUNE, BIG_TUNDRA, SMALL_TUNDRA
	const I := -1
	var rows := {
		TerrainType.CASTLE:       [30, 30, 30, 40, 30, 30, 40, 60, 40, 60, 40, 30],
		TerrainType.FORTRESS:     [30, 30, 30, 40, 30, 30, 40, 60, 30, 60, 40, 30],
		TerrainType.TOWER:        [30, 30, 30, 40, 30, 30, 40, 60, 40, 60, 40, 30],
		TerrainType.PLAIN:        [30, 30, 30, 30, 25, 25, 20, 40, 30, 60, 20, 25],
		TerrainType.FOREST:       [30, 30, 30, 40, 30, 25, 40, 60, 50, 40, 40, 25],
		TerrainType.RIVER:        [30, 30, 30, 30, 30, 80,  I, 20, 20, 60,  I, 80],
		TerrainType.OCEAN:        [30, 30, 30, 30, 80, 60,  I,  I,  I,  I,  I,  I],
		TerrainType.DESERT:       [30, 30, 30, 30, 25, 25, 30, 30, 30, 60, 30, 30],
		TerrainType.ROCKY_TRACTS: [30, 30, 30, 40,  I,  I, 60, 50, 40, 60, 60, 40],
		TerrainType.MOUNTAINS:    [30, 30, 30, 40,  I,  I, 60, 50, 40, 60, 60, 40],
		TerrainType.VOLCANOES:    [30, 30, 30,  I,  I,  I,  I,  I, 70,  I,  I, 20],
		TerrainType.SWAMP:        [60,  I, 70,  I,  I,  I, 20, 20, 20, 40, 20, 20],
		TerrainType.TUNDRA:       [30, 30, 30, 30, 60, 80, 20, 20, 20, 20, 20, 70],
	}
	for terrain in rows:
		var v: Array = rows[terrain]
		_defense[terrain] = {
			MovementType.HIGH_SKY: v[0],
			MovementType.SKY: v[1],
			MovementType.FIERY_SKY: v[2],
			MovementType.LOW_SKY: v[3],
			MovementType.BIG_OCEAN: v[4],
			MovementType.SMALL_OCEAN: v[5],
			MovementType.BIG_LAND: v[6],
			MovementType.SMALL_LAND: v[7],
			MovementType.FIERY_LAND: v[8],
			MovementType.DUNE: v[9],
			MovementType.BIG_TUNDRA: v[10],
			MovementType.SMALL_TUNDRA: v[11],
		}

#endregion
