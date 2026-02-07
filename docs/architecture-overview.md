# Master of Monsters - Game Architecture

## Overview
Master of Monsters is a turn-based strategy game with hexagonal grid maps. Players control Masters who summon monsters to conquer towers and defeat enemy masters.

## Core Architecture

### Game Loop Structure
```
Game Initialization → Configuration Phase → Turn Loop → End Game
                    ↳ Map Selection        ↳ Player Phase (Blue)
                    ↳ Master Selection      ↳ Player Phase (Red)
                    ↳ Kingdom Setup         ↳ Player Phase (Green)
                                           ↳ Player Phase (Yellow)
                                           ↳ New Turn
```

### Main Game States
- **GAME_STATE_MENU**: Main menu and game configuration
- **GAME_STATE_MAP_SETUP**: Map selection and kingdom configuration
- **GAME_STATE_PLAYING**: Active gameplay
- **GAME_STATE_BATTLE**: Combat resolution
- **GAME_STATE_GAME_OVER**: Victory/defeat conditions

### Turn Management System
- Sequential turn order: Blue → Red → Green → Yellow
- Each player turn consists of multiple phases:
  - Movement Phase
  - Combat Phase  
  - Magic Phase
  - Summoning Phase
  - End Turn

## Core Components

### 1. Map System
- **HexGrid**: Hexagonal tile-based map system
- **Terrain Types**: 13 different terrain types affecting movement and defense
- **Building System**: Castles, Fortresses, Towers with ownership mechanics
- **Coordinate System**: Hex-based positioning (K=25 format shown in manual)

### 2. Entity Management
- **Masters**: 5 unique player-controlled characters (Warlock, Sorcerer, Wizard, Necromancer, Summoner)
- **Monsters**: ~80 different units with unique stats and abilities
- **Forces**: 4 elemental summonable forces (Fire, Water, Air, Earth)
- **Units**: Base class for all moveable entities

### 3. Combat System
- **Turn-based Combat**: Initiative-based resolution
- **Terrain Modifiers**: Defense ratings based on terrain type
- **Time of Day Effects**: Morning/Daytime/Evening/Night impact combat effectiveness
- **Attack Types**: Short range (S) and Long range (L)

### 4. Magic System
- **Basic Magic**: Available to all masters (Heal, Sleep, Warp, etc.)
- **Special Magic**: Master-specific spells
- **MP System**: Magic Points resource management
- **Once-per-turn restriction**: Each magic spell limited to once per turn

### 5. Resource Management
- **Magic Points (MP)**: Used for summoning and casting spells
- **Tower Count**: Limits maximum number of summonable monsters
- **Monster Units**: Limited by tower count + 1

## Data Architecture

### Core Data Structures

#### Master Data
```gdscript
class Master:
    name: String
    type: MasterType  # Law, Chaos, Neutral
    alignment: String
    guardian_force: ForceType
    available_monsters: Array[MonsterType]
    special_magic: Array[MagicType]
    current_mp: int
    max_mp: int
```

#### Monster Data
```gdscript
class Monster:
    name: String
    hp: int
    max_hp: int
    mobility: int
    movement_range: MovementRange
    weapon: WeaponType
    alignment: Alignment  # Law, Chaos, Neutral
    master_restriction: Array[MasterType]
    level: int
    experience: int
    position: Vector2i  # Hex coordinates
    has_acted: bool
```

#### Terrain Data
```gdscript
class TerrainType:
    name: String
    movement_cost: Dictionary  # Per movement type
    defense_bonus: Dictionary  # Per monster type
    passable: Dictionary        # Per movement type
```

## System Architecture

### 1. Input System
- **Command Menu System**: Context-sensitive action menus
- **Cursor Management**: Hex-based cursor navigation
- **Button Mapping**: A (Command), C (Confirm/Action), D (Direction)

### 2. UI System
- **Map View**: Primary game view with close-up action
- **Mini-map**: Full map overview
- **Status Indicators**: Turn info, kingdom stats, monster info
- **Battle Screen**: Combat visualization
- **Command Windows**: Action menus and sub-menus

### 3. State Management
- **Game State Machine**: Manages major game states
- **Turn Manager**: Controls turn order and phase transitions
- **Entity State Manager**: Tracks individual entity states

### 4. AI System
- **Computer Opponents**: AI-controlled masters
- **Help System**: AI-assisted move suggestions
- **Pathfinding**: Hex-based movement calculation

### 5. Save System
- **Game State Serialization**: Save/load game progress
- **Campaign Progression**: Track monster advancement across maps

## Performance Considerations

### Hex Grid Optimization
- **Neighbor Caching**: Pre-computed hex neighbors
- **Pathfinding Optimization**: A* algorithm adapted for hex grids
- **Visibility Culling**: Only render visible portions of map

### Entity Management
- **Object Pooling**: Reuse monster objects
- **Efficient Updates**: Only update active entities
- **Batch Operations**: Group similar operations

## Technical Requirements

### Godot 4.6 Implementation
- **Scene Structure**: Component-based architecture
- **Script Organization**: Separate systems for different concerns
- **Resource Management**: Efficient use of Godot's resource system
- **Signal System**: Event-driven communication between systems

### Testing Strategy
- **Unit Tests**: Individual component testing
- **Integration Tests**: System interaction testing
- **Gameplay Tests**: End-to-end game flow testing