# Data Structures and Entities

## Core Entity Definitions

### 1. Master Entity
```gdscript
class_name Master
extends Node2D

enum MasterType { WARLOCK, SORCERER, WIZARD, NECROMANCER, SUMMONER }
enum Alignment { LAW, CHAOS, NEUTRAL }

@export var master_type: MasterType
@export var alignment: Alignment
@export var kingdom_color: Color

# Core properties
var name: String
var current_mp: int
var max_mp: int
var position: Vector2i  # Hex coordinates
var is_player_controlled: bool = true
var has_acted_this_turn: bool = false

# Available abilities
var available_monsters: Array[MonsterType]
var special_magic: Array[MagicType]
var guardian_force: ForceType

# Buildings controlled
var controlled_buildings: Array[Building]

func _init(master_setup: MasterData):
    name = master_setup.name
    master_type = master_setup.type
    alignment = master_setup.alignment
    current_mp = master_setup.starting_mp
    max_mp = master_setup.starting_mp
    available_monsters = master_setup.monster_types
    special_magic = master_setup.magic_types
    guardian_force = master_setup.force_type
```

### 2. Monster Entity
```gdscript
class_name Monster
extends Node2D

enum MovementType {
    HIGH_SKY,      # Flying units with high altitude
    SKY,           # Standard flying units  
    FIERY_SKY,     # Fire-based flying units
    LOW_SKY,       # Low-altitude flying units
    BIG_OCEAN,     # Large aquatic units
    SMALL_OCEAN,   # Small aquatic units
    BIG_LAND,      # Large land units
    SMALL_LAND,    # Small land units
    FIERY_LAND,    # Fire-based land units
    DUNE,          # Desert-adapted units
    BIG_TUNDRA,    # Large cold-adapted units
    SMALL_TUNDRA   # Small cold-adapted units
}

@export var monster_type: MonsterType
@export var movement_type: MovementType
@export var alignment: Alignment

# Combat properties
var hp: int
var max_hp: int
var level: int = 1
var experience: int = 0

# Movement properties
var mobility: int  # Movement points per turn
var weapon_type: WeaponType
var attack_range: int  # Short (S) or Long (L)
var has_acted: bool = false

# Position and ownership
var position: Vector2i
var master: Master
var kingdom_color: Color

# Status effects
var status_effects: Array[StatusEffect]

func can_move_to(target_hex: Vector2i, terrain: TerrainType) -> bool:
    var movement_cost = get_movement_cost(terrain, movement_type)
    return movement_cost > 0 and movement_cost <= mobility

func take_damage(damage: int) -> bool:
    hp -= damage
    if hp <= 0:
        die()
        return true
    return false
```

### 3. Force Entity
```gdscript
class_name Force
extends Monster

enum ForceType { FIRE, WATER, AIR, EARTH }

@export var force_type: ForceType
var summoning_master: Master
var temporary: bool = true  # Forces don't persist between maps

func _init(type: ForceType, master: Master):
    force_type = type
    summoning_master = master
    hp = 100  # All forces have 100 HP
    max_hp = 100
    master = master
    temporary = true
    
    # Set weapon based on force type
    match force_type:
        ForceType.FIRE:
            weapon_type = WeaponType.FIRE_BALL
        ForceType.WATER:
            weapon_type = WeaponType.FIRE_BALL  # Manual says water uses fire ball
        ForceType.AIR:
            weapon_type = WeaponType.C_PRESS
        ForceType.EARTH:
            weapon_type = WeaponType.HELLFIRE
```

### 4. Building System
```gdscript
class_name Building
extends Node2D

enum BuildingType { CASTLE, FORTRESS, TOWER }
enum OwnershipState { NEUTRAL, PLAYER_CONTROLLED }

@export var building_type: BuildingType
@export var position: Vector2i

var ownership: OwnershipState = OwnershipState.NEUTRAL
var controlling_master: Master
var kingdom_color: Color = Color.LIGHT_BLUE  # Neutral color

# Defense ratings
var defense_bonus: int

func _init(type: BuildingType, pos: Vector2i):
    building_type = type
    position = pos
    
    # Set defense bonuses based on building type
    match building_type:
        BuildingType.CASTLE:
            defense_bonus = 60
        BuildingType.FORTRESS:
            defense_bonus = 40
        BuildingType.TOWER:
            defense_bonus = 40

func occupy(new_master: Master):
    ownership = OwnershipState.PLAYER_CONTROLLED
    controlling_master = new_master
    kingdom_color = new_master.kingdom_color

func become_neutral():
    ownership = OwnershipState.NEUTRAL
    controlling_master = null
    kingdom_color = Color.LIGHT_BLUE
```

## 5. Terrain System
```gdscript
class_name TerrainType
extends Resource

enum TerrainID {
    CASTLE, FORTRESS, TOWER, PLAIN, FOREST, RIVER, 
    OCEAN, DESERT, ROCKY_TRACTS, MOUNTAINS, VOLCANOES, SWAMP, TUNDRA
}

@export var terrain_id: TerrainID
@export var name: String
@export var movement_costs: Dictionary  # MovementType -> cost
@export var defense_bonuses: Dictionary  # Monster alignment/type -> bonus
@export var passable: Dictionary        # MovementType -> bool

func get_movement_cost_for_unit(movement_type: MovementType) -> int:
    if movement_type in passable and not passable[movement_type]:
        return -1  # Impassable
    return movement_costs.get(movement_type, 1)

func get_defense_bonus_for_unit(unit_alignment: Alignment, movement_type: MovementType) -> int:
    var key = str(unit_alignment) + "_" + str(movement_type)
    return defense_bonuses.get(key, 0)
```

## 6. Magic System Data
```gdscript
class_name MagicType
extends Resource

enum SpellID {
    # Basic Magic
    HEAL_ALL, HEAL, SLEEP, AWAKEN, WARP,
    AGAIN, METEOR, STREAM, MIND,
    
    # Special Magic by Master
    SHIELD, STORM,           # Warlock
    QUICK, REFRESH,          # Sorcerer  
    STONE, FAST,             # Wizard
    REVERSE, CONFUSE,        # Necromancer
    SONIC_BOOM, TOWER_HEAL   # Summoner
}

@export var spell_id: SpellID
@export var name: String
@export var mp_cost: int
@export var target_type: TargetType
@export var range: int
@export var master_restriction: MasterType = MasterType.NONE  # NONE for basic magic

enum TargetType {
    SELF, ALLY_SINGLE, ALLY_ALL, ENEMY_SINGLE, 
    ENEMY_ALL, ANY_SINGLE, ANY_ALL, AREA_HEX, AREA_MAP
}
```

## 7. Weapon System
```gdscript
class_name WeaponType
extends Resource

enum WeaponID {
    LIGHTNING, H_THUNDER, M_BLAST, M_ARROW, M_STORM,
    FIRE_BALL, F_PRESS, C_BALL, C_PRESS, SPEAR, SWORD,
    HELLFIRE, FIST, DEATH_CRY, SWORD_F, ICE_SWORD
}

@export var weapon_id: WeaponID
@export var name: String
@export var base_damage: int
@export var damage_range: int  # Damage variance
@export var special_effects: Array[String]
```

## 8. Game State Data
```gdscript
class_name GameState
extends Resource

var current_turn: int = 1
var current_player: int = 0  # 0=Blue, 1=Red, 2=Green, 3=Yellow
var time_of_day: TimeOfDay = TimeOfDay.MORNING
var game_mode: GameMode

var players: Array[Master] = []
var map_data: MapData
var all_units: Array[Monster] = []
var all_buildings: Array[Building] = []

enum GameMode { CAMPAIGN, MAP }
enum TimeOfDay { MORNING, DAYTIME, EVENING, NIGHT }

func advance_turn():
    current_player = (current_player + 1) % 4
    if current_player == 0:
        current_turn += 1
        advance_time_of_day()

func advance_time_of_day():
    var current_index = time_of_day
    time_of_day = TimeOfDay((current_index + 1) % TimeOfDay.size())
```

## 9. Map Data Structure
```gdscript
class_name MapData
extends Resource

@export var map_name: String
@export var map_size: Vector2i  # Width, Height in hexes
@export var hex_grid: Array[TerrainType]  # 2D array flattened
@export var building_positions: Dictionary  # Vector2i -> Building
@export var starting_positions: Dictionary  # MasterType -> Vector2i

func get_terrain_at(hex: Vector2i) -> TerrainType:
    var index = hex.y * map_size.x + hex.x
    return hex_grid[index]

func get_building_at(hex: Vector2i) -> Building:
    return building_positions.get(hex, null)

func is_valid_hex(hex: Vector2i) -> bool:
    return hex.x >= 0 and hex.x < map_size.x and hex.y >= 0 and hex.y < map_size.y
```

## 10. Status Effects System
```gdscript
class_name StatusEffect
extends Resource

enum EffectType { SLEEP, STONE, CONFUSED, QUICK, SHIELDED }

@export var effect_type: EffectType
@export var duration: int  # Turns remaining
@export var source: Master  # Who applied the effect
@export var strength: int  # Effect power/strength

func apply_to_unit(unit: Monster):
    match effect_type:
        EffectType.SLEEP:
            unit.has_acted = true  # Cannot act
        EffectType.STONE:
            unit.has_acted = true  # Cannot move
        EffectType.QUICK:
            unit.mobility += strength
        EffectType.SHIELDED:
            # Add defense bonus (handled in combat calculation)
            pass

func remove_from_unit(unit: Monster):
    match effect_type:
        EffectType.QUICK:
            unit.mobility -= strength
        EffectType.SHIELDED:
            # Remove defense bonus
            pass
```

## 11. Battle Result Data
```gdscript
class_name BattleResult
extends Resource

var attacker: Monster
var defender: Monster
var hit_success: bool
var damage_dealt: int
var defender_died: bool
var terrain_modifier: float
var time_modifier: float

func _init(att: Monster, def: Monster, hit: bool, dmg: int, died: bool = false):
    attacker = att
    defender = def
    hit_success = hit
    damage_dealt = dmg
    defender_died = died
```

## Data Configuration Files

### Master Configuration
```gdscript
# masters/warlock.gd
class_name WarlockData
extends MasterData

func _init():
    name = "Warlock"
    type = Master.MasterType.WARLOCK
    alignment = Master.Alignment.LAW
    starting_mp = 50
    monster_types = [
        MonsterType.DRAGON, MonsterType.ROAMER, MonsterType.TROLL,
        MonsterType.PHOENIX, MonsterType.MANTICORE, MonsterType.SPHYNX
    ]
    magic_types = [
        MagicType.new(MagicType.SpellID.SHIELD, 20),
        MagicType.new(MagicType.SpellID.STORM, 30)
    ]
    force_type = Force.ForceType.FIRE
```

### Monster Configuration  
```gdscript
# monsters/angel.gd
class_name AngelData
extends MonsterData

func _init():
    name = "Angel"
    hp = 30
    mobility = 6
    movement_type = Monster.MovementType.LOW_SKY
    weapon_type = WeaponType.LIGHTNING
    alignment = Monster.Alignment.LAW
    master_restrictions = [Master.MasterType.SORCERER, Master.MasterType.SUMMONER]
    mp_cost = 15
```

### Terrain Configuration
```gdscript
# terrain/plain.gd
class_name PlainTerrain
extends TerrainType

func _init():
    terrain_id = TerrainID.PLAIN
    name = "Plain"
    
    # Movement costs (1 = normal, >1 = difficult)
    movement_costs = {
        Monster.MovementType.HIGH_SKY: 1,
        Monster.MovementType.SKY: 1,
        Monster.MovementType.BIG_OCEAN: -1,  # Impassable
        # ... etc for all movement types
    }
    
    # Defense bonuses (percentage)
    defense_bonuses = {
        "LAW_HIGH_SKY": 30,
        "CHAOS_SMALL_LAND": 40,
        # ... etc for all combinations
    }
```