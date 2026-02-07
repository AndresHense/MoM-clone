# Technical Implementation Guide

## Godot 4.6 Implementation Strategy

### Project Structure
```
hexa-2/
├── scenes/
│   ├── main/
│   │   ├── main_menu.tscn
│   │   ├── game_setup.tscn
│   │   └── game.tscn
│   ├── ui/
│   │   ├── command_window.tscn
│   │   ├── battle_screen.tscn
│   │   └── status_panel.tscn
│   └── entities/
│       ├── master.tscn
│       ├── monster.tscn
│       └── building.tscn
├── scripts/
│   ├── core/
│   │   ├── game_manager.gd
│   │   ├── turn_manager.gd
│   │   └── state_manager.gd
│   ├── systems/
│   │   ├── hex_grid_system.gd
│   │   ├── combat_system.gd
│   │   ├── magic_system.gd
│   │   ├── ai_system.gd
│   │   └── save_system.gd
│   ├── entities/
│   │   ├── master.gd
│   │   ├── monster.gd
│   │   ├── force.gd
│   │   └── building.gd
│   ├── ui/
│   │   ├── command_window.gd
│   │   ├── battle_screen.gd
│   │   └── hud_controller.gd
│   └── data/
│       ├── master_data.gd
│       ├── monster_data.gd
│       └── terrain_data.gd
├── resources/
│   ├── masters/
│   ├── monsters/
│   ├── terrain/
│   └── magic/
└── tests/
    ├── test_combat_system.gd
    ├── test_hex_grid.gd
    └── test_turn_manager.gd
```

## Core Systems Implementation

### 1. Game Manager (Singleton)
```gdscript
# scripts/core/game_manager.gd
extends Node

signal game_state_changed(new_state: GameState.GameState)
signal turn_changed(new_turn: int, current_player: int)

@onready var hex_grid_system: HexGridSystem = $HexGridSystem
@onready var combat_system: CombatSystem = $CombatSystem
@onready var magic_system: MagicSystem = $MagicSystem
@onready var turn_manager: TurnManager = $TurnManager
@onready var ai_system: AISystem = $AISystem

var game_state: GameState
var current_map: MapData

func start_new_game(map_config: MapConfiguration):
    game_state = GameState.new()
    game_state.game_mode = map_config.game_mode
    current_map = load_map_data(map_config.map_name)
    
    initialize_players(map_config.player_configs)
    initialize_map()
    
    game_state_changed.emit(game_state)
    turn_manager.start_first_turn()

func initialize_players(player_configs: Array[PlayerConfig]):
    for i in range(player_configs.size()):
        var config = player_configs[i]
        var master = create_master(config.master_type, config.is_player)
        master.kingdom_color = get_kingdom_color(i)
        game_state.players.append(master)
        game_state.all_units.append(master)

func create_master(type: Master.MasterType, is_player: bool) -> Master:
    var master_data = load("res://resources/masters/%s.gd".format([type.to_string().to_lower()])).new()
    var master = Master.new(master_data)
    master.is_player_controlled = is_player
    return master
```

### 2. Hex Grid System
```gdscript
# scripts/systems/hex_grid_system.gd
extends Node

# Hex grid helper functions using axial coordinates
const HEX_DIRECTIONS = [
    Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1),
    Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1)
]

func get_hex_neighbors(hex: Vector2i) -> Array[Vector2i]:
    var neighbors: Array[Vector2i] = []
    for direction in HEX_DIRECTIONS:
        neighbors.append(hex + direction)
    return neighbors

func get_hex_distance(a: Vector2i, b: Vector2i) -> int:
    return (abs(a.x - b.x) + abs(a.x + a.y - b.x - b.y) + abs(a.y - b.y)) / 2

func get_hexes_in_range(center: Vector2i, range: int) -> Array[Vector2i]:
    var hexes: Array[Vector2i] = []
    for q in range(-range, range + 1):
        for r in range(max(-range, -q - range), min(range, -q + range) + 1):
            hexes.append(center + Vector2i(q, r))
    return hexes

func convert_to_pixel(hex: Vector2i) -> Vector2:
    var size = 32.0  # Hex size in pixels
    var x = size * (3.0/2.0 * hex.x)
    var y = size * (sqrt(3)/2.0 * hex.x + sqrt(3) * hex.y)
    return Vector2(x, y)

func convert_to_hex(pixel: Vector2) -> Vector2i:
    var size = 32.0
    var q = (2.0/3.0 * pixel.x) / size
    var r = (-1.0/3.0 * pixel.x + sqrt(3)/3.0 * pixel.y) / size
    return hex_round(Vector2(q, r))

func hex_round(hex: Vector2) -> Vector2i:
    var q = round(hex.x)
    var r = round(hex.y)
    var s = round(-hex.x - hex.y)
    var q_diff = abs(q - hex.x)
    var r_diff = abs(r - hex.y)
    var s_diff = abs(s - (-hex.x - hex.y))
    
    if q_diff > r_diff and q_diff > s_diff:
        q = -r - s
    elif r_diff > s_diff:
        r = -q - s
        
    return Vector2i(q, r)
```

### 3. Turn Manager
```gdscript
# scripts/core/turn_manager.gd
extends Node

signal phase_changed(new_phase: String)
signal player_turn_started(player: Master)
signal player_turn_ended(player: Master)

enum Phase { START, MOVEMENT, COMBAT, MAGIC, SUMMONING, END }

var current_phase: Phase = Phase.START
var current_player_index: int = 0

func start_first_turn():
    current_player_index = 0
    start_player_turn()

func start_player_turn():
    var current_player = GameManager.game_state.players[current_player_index]
    
    # Reset unit action flags
    reset_unit_actions(current_player)
    
    # Apply tower healing
    apply_tower_healing(current_player)
    
    player_turn_started.emit(current_player)
    advance_to_movement_phase()

func reset_unit_actions(master: Master):
    for unit in GameManager.game_state.all_units:
        if unit.master == master:
            unit.has_acted = false

func apply_tower_healing(master: Master):
    for building in master.controlled_buildings:
        if building.building_type == Building.BuildingType.TOWER:
            # Find monsters in towers and heal them
            for unit in GameManager.game_state.all_units:
                if unit.position == building.position and unit.master == master:
                    unit.hp = min(unit.hp + 10, unit.max_hp)

func advance_to_movement_phase():
    current_phase = Phase.MOVEMENT
    phase_changed.emit("Movement")

func end_current_phase():
    match current_phase:
        Phase.MOVEMENT:
            advance_to_combat_phase()
        Phase.COMBAT:
            advance_to_magic_phase()
        Phase.MAGIC:
            advance_to_summoning_phase()
        Phase.SUMMONING:
            end_player_turn()

func end_player_turn():
    var current_player = GameManager.game_state.players[current_player_index]
    player_turn_ended.emit(current_player)
    
    current_player_index = (current_player_index + 1) % 4
    
    if current_player_index == 0:
        GameManager.game_state.advance_turn()
    
    start_player_turn()
```

### 4. Combat System Implementation
```gdscript
# scripts/systems/combat_system.gd
extends Node

signal battle_completed(result: BattleResult)

func resolve_combat(attacker: Monster, defender: Monster) -> BattleResult:
    # Get terrain at defender's position
    var terrain = GameManager.hex_grid_system.get_terrain_at(defender.position)
    
    # Calculate attack success rate
    var base_success = calculate_base_success_rate(attacker, defender)
    var terrain_defense = terrain.get_defense_bonus_for_unit(defender.alignment, defender.movement_type)
    var time_modifier = get_time_of_day_modifier(attacker)
    
    var final_success_rate = base_success - terrain_defense + time_modifier
    final_success_rate = clamp(final_success_rate, 0, 99)
    
    # Determine if attack hits
    var hit_successful = randf() * 100 <= final_success_rate
    
    if hit_successful:
        var damage = calculate_damage(attacker, defender)
        var defender_died = defender.take_damage(damage)
        
        var result = BattleResult.new(attacker, defender, true, damage, defender_died)
        result.terrain_modifier = terrain_defense
        result.time_modifier = time_modifier
        
        if defender_died:
            remove_defeated_unit(defender)
        
        battle_completed.emit(result)
        return result
    else:
        var result = BattleResult.new(attacker, defender, false, 0, false)
        battle_completed.emit(result)
        return result

func calculate_base_success_rate(attacker: Monster, defender: Monster) -> float:
    # Base success depends on attacker vs defender level difference
    var level_difference = attacker.level - defender.level
    var base_rate = 50.0 + (level_difference * 5.0)
    return clamp(base_rate, 10.0, 90.0)

func get_time_of_day_modifier(unit: Monster) -> float:
    # Some units are stronger at certain times of day
    var time = GameManager.game_state.time_of_day
    
    match unit.alignment:
        Monster.Alignment.LAW:
            match time:
                GameState.TimeOfDay.DAYTIME:
                    return 10.0
                GameState.TimeOfDay.NIGHT:
                    return -10.0
        Monster.Alignment.CHAOS:
            match time:
                GameState.TimeOfDay.NIGHT:
                    return 10.0
                GameState.TimeOfDay.DAYTIME:
                    return -10.0
        _:
            return 0.0  # Neutral units unaffected

func remove_defeated_unit(unit: Monster):
    GameManager.game_state.all_units.erase(unit)
    unit.queue_free()
```

### 5. UI System Implementation
```gdscript
# scripts/ui/command_window.gd
extends Control

@onready var option_container: VBoxContainer = $VBoxContainer/OptionContainer
@onready var sub_menu_container: VBoxContainer = $VBoxContainer/SubMenuContainer

var current_options: Array[String] = []
var callback: Callable

func show_command_window(options: Array[String], position: Vector2, cb: Callable):
    current_options = options
    callback = cb
    global_position = position
    visible = true
    
    populate_options()

func populate_options():
    # Clear existing options
    for child in option_container.get_children():
        child.queue_free()
    
    # Add new options
    for i in range(current_options.size()):
        var button = Button.new()
        button.text = current_options[i]
        button.pressed.connect(_on_option_selected.bind(i))
        option_container.add_child(button)

func _on_option_selected(index: int):
    if callback.is_valid():
        callback.call(current_options[index])
    visible = false

func show_submenu(menu_type: String):
    sub_menu_container.visible = true
    
    match menu_type:
        "magic":
            show_magic_menu()
        "summon":
            show_summon_menu()
        "setup":
            show_setup_menu()

func show_magic_menu():
    var current_master = get_current_master()
    var available_spells = get_available_spells(current_master)
    
    for child in sub_menu_container.get_children():
        child.queue_free()
    
    for spell in available_spells:
        var button = Button.new()
        button.text = spell.name + " (MP: " + str(spell.mp_cost) + ")"
        button.disabled = current_master.current_mp < spell.mp_cost
        button.pressed.connect(_on_spell_selected.bind(spell))
        sub_menu_container.add_child(button)
```

## Component-Based Architecture

### 1. Input Component
```gdscript
# scripts/components/input_component.gd
extends Node

signal cursor_moved(new_position: Vector2i)
signal action_selected(action: String)
signal cancel_action()

@export var cursor_speed: float = 200.0
var cursor_position: Vector2i = Vector2i.ZERO
var is_active: bool = false

func _ready():
    process_mode = Node.PROCESS_MODE_WHEN_PAUSED

func _input(event):
    if not is_active:
        return
    
    if event is InputEventKey:
        match event.keycode:
            KEY_UP:
                move_cursor(Vector2i(0, -1))
            KEY_DOWN:
                move_cursor(Vector2i(0, 1))
            KEY_LEFT:
                move_cursor(Vector2i(-1, 0))
            KEY_RIGHT:
                move_cursor(Vector2i(1, 0))
            KEY_Z:  # A button equivalent
                action_selected.emit("confirm")
            KEY_X:  # B button equivalent
                cancel_action.emit()

func move_cursor(direction: Vector2i):
    var new_position = cursor_position + direction
    if GameManager.hex_grid_system.is_valid_hex(new_position):
        cursor_position = new_position
        cursor_moved.emit(new_position)
```

### 2. Movement Component
```gdscript
# scripts/components/movement_component.gd
extends Node

@export var unit: Monster
var movement_range: Array[Vector2i] = []
var selected_path: Array[Vector2i] = []

func calculate_movement_range() -> Array[Vector2i]:
    var reachable_hexes: Array[Vector2i] = []
    var max_range = unit.mobility
    
    # Use BFS to find all reachable hexes
    var queue = [{ "pos": unit.position, "cost": 0 }]
    var visited = {unit.position: 0}
    
    while not queue.is_empty():
        var current = queue.pop_front()
        
        for neighbor in GameManager.hex_grid_system.get_hex_neighbors(current.pos):
            if not GameManager.hex_grid_system.is_valid_hex(neighbor):
                continue
            
            var terrain = GameManager.hex_grid_system.get_terrain_at(neighbor)
            var move_cost = terrain.get_movement_cost_for_unit(unit.movement_type)
            
            if move_cost < 0:  # Impassable
                continue
            
            var total_cost = current.cost + move_cost
            
            if total_cost <= max_range:
                if not visited.has(neighbor) or visited[neighbor] > total_cost:
                    visited[neighbor] = total_cost
                    reachable_hexes.append(neighbor)
                    queue.append({ "pos": neighbor, "cost": total_cost })
    
    movement_range = reachable_hexes
    return reachable_hexes

func move_to_position(target: Vector2i) -> bool:
    if target in movement_range:
        # Calculate and execute path
        var path = find_path(unit.position, target)
        if not path.is_empty():
            execute_movement(path)
            return true
    return false
```

## Testing Strategy

### 1. Unit Tests with GUT
```gdscript
# tests/test_hex_grid_system.gd
extends GutTest

var hex_grid_system: HexGridSystem

func before_each():
    hex_grid_system = HexGridSystem.new()

func test_get_hex_neighbors():
    var hex = Vector2i(0, 0)
    var neighbors = hex_grid_system.get_hex_neighbors(hex)
    assert_eq(neighbors.size(), 6)
    assert_true(Vector2i(1, 0) in neighbors)
    assert_true(Vector2i(0, 1) in neighbors)

func test_get_hex_distance():
    var a = Vector2i(0, 0)
    var b = Vector2i(1, 0)
    var distance = hex_grid_system.get_hex_distance(a, b)
    assert_eq(distance, 1)

func test_get_hexes_in_range():
    var center = Vector2i(0, 0)
    var hexes = hex_grid_system.get_hexes_in_range(center, 1)
    assert_eq(hexes.size(), 7)  # Center + 6 neighbors
```

### 2. Integration Tests
```gdscript
# tests/test_combat_integration.gd
extends GutTest

var combat_system: CombatSystem
var attacker: Monster
var defender: Monster

func before_each():
    combat_system = CombatSystem.new()
    # Setup test monsters
    attacker = Monster.new()
    defender = Monster.new()

func test_combat_resolution():
    var result = combat_system.resolve_combat(attacker, defender)
    assert_true(result is BattleResult)
    assert_eq(result.attacker, attacker)
    assert_eq(result.defender, defender)
```

## Performance Optimizations

### 1. Hex Grid Rendering
```gdscript
# Only render visible hexes
func _process(_delta):
    var visible_hexes = get_visible_hexes()
    for hex in visible_hexes:
        if not hex_rendered(hex):
            render_hex(hex)
    
    # Clean up off-screen hexes
    cleanup_offscreen_hexes()
```

### 2. Object Pooling
```gdscript
# Pool monsters for frequent creation/destruction
var monster_pool: Array[Monster] = []

func get_monster_from_pool() -> Monster:
    if monster_pool.is_empty():
        return Monster.new()
    return monster_pool.pop_back()

func return_monster_to_pool(monster: Monster):
    monster.reset()
    monster_pool.append(monster)
```

This implementation guide provides the foundational structure for implementing Master of Monsters in Godot 4.6, following the game's mechanics described in the manual while maintaining clean, modular architecture suitable for team development.