# Master of Monsters - Game Architecture

## Overview
Master of Monsters is a turn-based strategy game on hexagonal grid maps. Players control Masters (magicians) who summon monsters, capture towers, and defeat enemy masters. The game features 5 unique masters, ~80 monsters, 13 terrain types, and a magic system.

## Core Game Loop

```
Game Start
  -> Configuration (map, masters, player/computer, magic power)
  -> Turn Loop
       -> Blue Phase (player or computer)
       -> Red Phase
       -> Green Phase
       -> Yellow Phase
       -> Time of Day advances
       -> New Turn
  -> Game Over (conquest / master defeated / time expired)
```

### Within Each Player Phase (Free-Form)
```
Turn Start
  -> Reset unit action flags ("E" marks removed)
  -> Apply tower healing to stationed monsters
  -> Player freely performs actions in any order:
       - Select unit -> Move / Fight (context menu)
       - Command Window (A button):
           SUMMON, CALL, MAGIC, FORCE, TABLE, HELP, SET UP
       - Units get "E" mark after acting
  -> Player selects END
  -> Next kingdom's phase begins
```

**Key**: There are NO sequential sub-phases within a turn. Players choose actions freely.

## Main Game States

| State | Description |
|-------|-------------|
| **CONFIGURATION** | Map selection, master selection, player/computer assignment, magic power setup |
| **MAP_VIEW** | Main gameplay - hex map with cursor navigation, unit selection, movement |
| **COMMAND_WINDOW** | Command menu open (SUMMON, CALL, MAGIC, FORCE, TABLE, HELP, SET UP) |
| **UNIT_CONTEXT_MENU** | Unit selected - showing Move/Fight or OK/Fight/Return options |
| **MOVEMENT_SELECT** | Showing movement range, player choosing target hex |
| **BATTLE** | Combat resolution screen with animated fight, HP bars, success rate |
| **GAME_OVER** | Victory, defeat, or tie screen |

## Core Systems

### 1. Map System
- **Hex Grid**: Pointy-top hexagonal tiles, 13 terrain types
- **Buildings**: Castles (1 per kingdom), Fortresses (adjacent to castle), Towers (capturable)
- **Coordinate System**: Hex-based positioning (original displays as K=value)
- **Minimap**: Full map overview in corner, shows current view area

### 2. Entity Management
- **Masters**: 5 unique magicians (Warlock, Sorcerer, Wizard, Necromancer, Summoner)
  - Can only move between own castle/fortress/towers
  - Each has unique monster roster, special magic, and guardian force
  - Three alignments: Law (Warlock, Sorcerer), Chaos (Wizard, Necromancer), Neutral (Summoner)
- **Monsters**: ~80 different units grouped by movement type and alignment
  - 12 movement types determining terrain traversal
  - Level/experience progression system
  - Weapons with short/long range options
- **Forces**: 4 elemental summons (Fire, Water, Air, Earth)
  - Temporary combatants, 100 HP, no leveling
  - One per master, assigned by master type

### 3. Combat System
- **Two initiation paths**: Adjacent-at-start or move-then-fight
- **Range selection**: Short (S) or Long (L) before each battle
- **Success rate**: Affected by terrain defense, time of day, and level difference
- **Battle screen**: Shows attacker/defender, HP bars, success rate, animated combat
- **Return mechanic**: After moving, player can undo move before confirming

### 4. Magic System
- **Basic magic**: 9 spells available to all masters (Heal, Sleep, Warp, Meteor, etc.)
- **Special magic**: 2 spells per master (10 unique spells total)
- **Restriction**: One spell per turn, costs MP, cannot target masters
- **Area spells**: Meteor and Stream can hit allies too

### 5. Resource Management
- **MP (Magic Points)**: Shared pool for summoning, magic, and forces
- **Unit limit**: Controlled towers + 1
- **Tower control**: Key strategic resource

### 6. Command Window
Central menu system with 7+1 commands:
- **SUMMON**: Summon monsters at adjacent buildings
- **CALL**: Recall Table for campaign progression (map 2+)
- **MAGIC**: Cast spells
- **FORCE**: Summon elemental force for combat
- **TABLE**: View game statistics (informational only)
- **HELP**: AI movement suggestions
- **SET UP**: Save, Player control, Speed, Music settings
- **END**: Finish turn

## Screen Layout (from manual)

### Map Screen
1. **View map**: Close-up of hex grid with units and terrain
2. **Full map (minimap)**: Overview showing current view area
3. **Kingdom indicator**: Color of current active kingdom
4. **Turn info**: Current master, turn number, cursor coordinates
5. **Time of day**: Morning / Daytime / Evening / Night
6. **Unit info**: Monster under cursor with experience level
7. **Kingdom status bar**: Per-kingdom stats: MP | T (towers) | M (monsters)

### Battle Screen
1. Monster name and side (attack/defense)
2. Kingdom color
3. Attack success rate percentage
4. Experience level
5. HP bar (current/max)
6. Animated combat scene

## Data Architecture

### Core Entities
- **Master**: name, type, alignment, MP, position, controlled buildings, monster roster, special magic, guardian force
- **Monster**: name, HP, mobility, movement type, weapon, alignment, level, experience, position, has_acted flag, status effects
- **Force**: type (Fire/Water/Air/Earth), HP (fixed 100), weapon, associated master
- **Building**: type (Castle/Fortress/Tower), position, owner, kingdom color
- **Terrain**: type (13 kinds), movement costs per movement type, defense bonuses, passability

### Game State
- Current turn number
- Current player index (0-3 for Blue/Red/Green/Yellow)
- Time of day (4 states, cycles per turn)
- Game mode (Campaign or Map)
- All players, units, buildings
- Map data

## Technical Considerations

### Hex Grid
- Neighbor caching for performance (already implemented in project)
- BFS-based movement range calculation with terrain costs
- Pathfinding adapted for hex grids

### Performance
- Only render visible portion of map
- Object pooling for frequent entity creation
- Efficient delta caching for hex neighbors

### Signal-Based Architecture
The existing project uses signal-based decoupling between components:
- InputComponent emits move/action requests
- MovementComponent processes moves and emits position changes
- ActionPopupComponent handles command window UI
- GameStateManager tracks game/turn/phase state
- BorderComponent renders visual feedback
