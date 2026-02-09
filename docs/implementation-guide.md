# Technical Implementation Guide

## Current Project Structure

```
hexa-2/
├── scripts/                    # All game scripts (flat structure)
│   ├── game_state_manager.gd   # [IMPLEMENTED] State machine, turn/phase management, persistence
│   ├── input_component.gd      # [IMPLEMENTED] Player input handling, movement signals
│   ├── movement_component.gd   # [IMPLEMENTED] Hex grid movement, camera scroll, neighbor caching
│   ├── action_popup_component.gd # [IMPLEMENTED] Action menu UI (6-button grid navigation)
│   └── border_component.gd     # [IMPLEMENTED] Hex border visual rendering
├── scenes/
│   ├── action_popup.tscn       # Main action menu (SUMMON, TABLE, MAGIC, SET UP, FORCE, END)
│   ├── summon_popup.tscn       # Sub-popup placeholder
│   ├── table_popup.tscn        # Sub-popup placeholder
│   ├── magic_popup.tscn        # Sub-popup placeholder
│   ├── set_up_popup.tscn       # Sub-popup placeholder
│   ├── force_popup.tscn        # Sub-popup placeholder
│   └── end_popup.tscn          # Sub-popup placeholder
├── tests/                      # GUT test files
│   ├── test_game_state_manager.gd
│   ├── test_action_popup_component.gd
│   ├── test_movement_*.gd      # Multiple movement test files
│   ├── test_camera_*.gd        # Camera behavior tests
│   ├── fake_tilemap.gd         # Test double
│   └── ...
├── assets/themes/              # UI themes
├── addons/gut/                 # GUT testing framework
├── node_2d.tscn                # Main scene
├── project.godot               # Project config (autoloads, input mapping)
├── doc/manual.md               # Original game manual
└── docs/                       # Design documentation (this directory)
```

## What's Implemented vs Planned

### Implemented (Current State)

| Component | File | Status |
|-----------|------|--------|
| GameStateManager | `scripts/game_state_manager.gd` | Autoload singleton. State/Turn/Phase enums. Transitions with validation. Save/load to JSON. Reset. |
| InputComponent | `scripts/input_component.gd` | Keyboard + gamepad input. Emits movement signals. Zigzag movement for hex grid. |
| MovementComponent | `scripts/movement_component.gd` | Hex grid movement. Camera scrolling. Neighbor delta caching. Test injection interfaces. |
| ActionPopupComponent | `scripts/action_popup_component.gd` | 6-button popup (2x3 grid). Keyboard/gamepad navigation. Emits popup_opened and turn_ended signals. |
| BorderComponent | `scripts/border_component.gd` | Hex border rendering around player position. |

### Not Yet Implemented

| System | Priority | Notes |
|--------|----------|-------|
| **Entity System** (Master, Monster, Force) | P1 | Need data structures from `data-structures.md`. Start with Master entity. |
| **Combat System** | P1 | Success rate, terrain defense, time-of-day modifiers. Battle screen UI. |
| **Magic System** | P1 | 9 basic + 10 special spells. MP cost management. Once-per-turn restriction. |
| **Summoning System** | P1 | Building adjacency check. Unit limit (towers+1). MP cost. Monster roster per master. |
| **Force System** | P2 | Elemental summons. One-per-turn. HP doesn't recover. |
| **Terrain System** | P1 | 13 types with movement costs and defense bonuses per movement type. |
| **Building Ownership** | P1 | Tower capture on "OK". Color changes. Neutral on master defeat. |
| **Time of Day** | P2 | 4 increments cycling per turn. Affects combat for Law/Chaos. |
| **Unit Context Menus** | P1 | Move/Fight when selecting unit. OK/Fight/Return after moving. |
| **Movement Range Display** | P1 | BFS calculation showing reachable hexes. Monotone for unreachable. |
| **AI System** | P3 | Computer-controlled masters. Help command suggestions. |
| **Campaign System** | P3 | 8-map progression. Monster carry-over. Recall Table. |
| **Battle Screen UI** | P2 | Animated combat. HP bars. Success rate display. |
| **Minimap** | P3 | Full map overview with current view indicator. |
| **Game Configuration Screen** | P2 | Map selection, master choice, player/computer, MP config. |

## Architecture Patterns (from existing code)

### Signal-Based Communication
All components use Godot signals for decoupling:
```
InputComponent ---[move_requested(dir)]--> MovementComponent
MovementComponent ---[position_changed(coord)]--> BorderComponent, Camera
ActionPopupComponent ---[popup_opened(type)]--> GameStateManager
ActionPopupComponent ---[turn_ended]--> GameStateManager
GameStateManager ---[state_changed, turn_changed, phase_changed]--> Any listener
```

### Test Injection
Components expose setter methods for test doubles:
- `set_tilemap_for_testing(fake_tilemap)`
- `set_camera_for_testing(fake_camera)`

This allows unit testing without loading full scenes.

### Fake Objects Pattern
Tests use lightweight fakes instead of Godot mocks:
- `FakeTileMapLayer`: Simulates tilemap for movement tests
- `FakeCamera`: Simulates camera for scroll tests
- `FakeButton`: Simulates UI buttons for popup tests

## Recommended Implementation Order

Based on the manual and current state, recommended next steps:

### Phase 1: Core Data & Terrain
1. Define terrain data (13 types with movement costs and defense tables)
2. Implement terrain lookup system on hex grid
3. Tests for terrain movement costs and passability

### Phase 2: Entities
1. Master entity (properties, position, MP, monster roster)
2. Monster entity (HP, mobility, movement type, level, weapon, has_acted)
3. Building entity (type, position, owner, color)
4. Force entity (type, HP, weapon)

### Phase 3: Core Gameplay Loop
1. Unit selection and context menus (Move/Fight, OK/Fight/Return)
2. Movement range calculation (BFS with terrain costs)
3. Movement range display (highlight reachable, monotone unreachable)
4. Tower occupation mechanic

### Phase 4: Combat
1. Combat initiation (two paths from manual)
2. Attack range selection (S/L)
3. Success rate calculation (terrain, time, level)
4. Damage resolution and death
5. Battle screen UI

### Phase 5: Magic & Summoning
1. MP management
2. Basic magic spells (9 spells)
3. Special magic (2 per master)
4. Summoning rules (building adjacency, unit limit, MP cost)
5. Force summoning (one per turn, no recovery)

### Phase 6: Turn Management Integration
1. Wire GameStateManager to kingdom rotation (Blue->Red->Green->Yellow)
2. Time of day cycling
3. Start-of-turn effects (reset actions, tower healing)
4. End turn via command window

### Phase 7: AI & Polish
1. Computer opponent basic AI
2. Help command
3. Campaign progression
4. Game configuration screen

## Testing Strategy

### Framework
- **GUT 9.5.0** for all tests
- Run: `./godot.x86_64 --headless --script res://addons/gut/gut_cmdln.gd -gdir=res://tests`
- Tests extend `GutTest`, use `add_child_autofree()` for nodes

### Patterns Used
- **Signal watching**: `watch_signals()` + `assert_signal_emitted()`
- **Fake objects**: Lightweight doubles for dependencies
- **Test injection**: Setter methods for swapping dependencies
- **before_each/after_each**: Fresh state per test

### Test Naming
`test_[component]_[should/does]_[behavior]_[condition]()`

Example: `test_movement_should_prevent_invalid_tile_access()`
