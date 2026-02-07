# Game Systems and Mechanics

## 1. Turn-Based System

### Turn Order
- **Sequential Execution**: Blue → Red → Green → Yellow
- **Turn Structure**: Each player completes all actions before next player
- **Turn Counter**: Tracks overall game progress
- **Time of Day**: Morning → Daytime → Evening → Night (cycles each turn)

### Phase System
Each player turn consists of:
1. **Start Phase**: Reset unit action flags, apply tower healing
2. **Movement Phase**: Move units on hex grid
3. **Combat Phase**: Resolve battles between adjacent units
4. **Magic Phase**: Cast spells (once per turn per spell)
5. **Summoning Phase**: Summon new monsters at controlled buildings
6. **End Phase**: Finalize actions, advance to next player

## 2. Hex Grid Movement System

### Grid Layout
- **Pointy-top Hexagons**: Standard hex grid orientation
- **Coordinate System**: Axial or cube coordinates for hex positioning
- **Neighbor Calculation**: Six directions of movement

### Movement Rules
```gdscript
# Movement range calculation based on monster mobility and terrain
func calculate_movement_range(monster: Monster, position: Vector2i) -> Array[Vector2i]:
    var reachable_hexes: Array[Vector2i] = []
    var movement_points = monster.mobility
    
    # BFS algorithm considering terrain costs
    var queue = [{ "pos": position, "cost": 0 }]
    var visited = {position: true}
    
    while not queue.is_empty():
        var current = queue.pop_front()
        if current.cost >= movement_points:
            continue
            
        for neighbor in get_hex_neighbors(current.pos):
            if not visited.has(neighbor):
                var terrain_cost = get_terrain_movement_cost(neighbor, monster.movement_range)
                var total_cost = current.cost + terrain_cost
                
                if total_cost <= movement_points:
                    reachable_hexes.append(neighbor)
                    visited[neighbor] = true
                    queue.append({ "pos": neighbor, "cost": total_cost })
    
    return reachable_hexes
```

### Terrain Movement Costs
- **Plains**: Standard movement cost (1 point)
- **Forests**: Higher cost for non-flying units
- **Mountains**: Impassable for most units
- **Water**: Only aquatic/flying units can pass
- **Special Terrain**: Unique movement restrictions per monster type

## 3. Combat System

### Combat Resolution
```gdscript
func resolve_combat(attacker: Monster, defender: Monster, terrain: TerrainType) -> BattleResult:
    # Calculate attack success rate
    var base_success = calculate_base_success_rate(attacker, defender)
    var terrain_modifier = get_terrain_defense_bonus(defender, terrain)
    var time_modifier = get_time_of_day_modifier(attacker)
    
    var success_rate = base_success - terrain_modifier + time_modifier
    
    # Roll for hit
    if randf() * 100 <= success_rate:
        var damage = calculate_damage(attacker, defender)
        defender.hp -= damage
        
        if defender.hp <= 0:
            return BattleResult.new(attacker, defender, true, damage)
        else:
            return BattleResult.new(attacker, defender, false, damage)
    else:
        return BattleResult.new(attacker, defender, false, 0)
```

### Defense Rating System
Based on terrain and monster type combination:
- **Master**: 60% defense in castles, 40% in towers/fortresses
- **Flying Types**: 30-70% depending on terrain suitability
- **Aquatic Types**: 60-80% in water, reduced on land
- **Land Types**: 20-60% varying by terrain
- **Specialized Types**: Higher defense in preferred terrain

### Attack Types
- **Short Range (S)**: Melee or close-quarters combat
- **Long Range (L)**: Ranged attacks from distance
- **Special Attacks**: Magic-based attacks bypassing some defenses

## 4. Magic System

### Spell Categories
```gdscript
enum SpellType {
    BASIC_HEAL,      # Heal, Heal All
    BASIC_CONTROL,   # Sleep, Awaken
    BASIC_UTILITY,   # Warp, Again
    BASIC_OFFENSE,   # Meteor, Stream, Mind
    SPECIAL_DEFENSE, # Shield, Stone, Refresh
    SPECIAL_OFFENSE, # Storm, Quick, Confuse
    SPECIAL_UNIQUE   # Reverse, Sonic Boom, Tower Heal
}
```

### Spell Implementation
```gdscript
class MagicSpell:
    var name: String
    var mp_cost: int
    var spell_type: SpellType
    var target_type: TargetType  # Self, Ally, Enemy, Any, Area
    var range: int
    var once_per_turn: bool = true
    
    func cast_spell(caster: Master, target: Variant) -> SpellResult:
        if caster.current_mp < mp_cost:
            return SpellResult.new(false, "Insufficient MP")
            
        caster.current_mp -= mp_cost
        return apply_spell_effect(caster, target)
```

### Magic Restrictions
- **Once Per Turn**: Each spell can only be cast once per turn
- **MP Management**: Limited by master's maximum MP
- **Master Restrictions**: Some spells only available to specific masters

## 5. Summoning System

### Summoning Rules
```gdscript
func can_summon_monster(master: Master, monster_type: MonsterType, position: Vector2i) -> bool:
    # Check if master is adjacent to controlled building
    if not is_adjacent_to_controlled_building(master, position):
        return false
        
    # Check if monster type is available to master
    if not master.available_monsters.has(monster_type):
        return false
        
    # Check unit limit (towers + 1)
    var current_units = get_controlled_monsters(master).size()
    var max_units = get_controlled_towers(master).size() + 1
    
    if current_units >= max_units:
        return false
        
    # Check MP cost
    if master.current_mp < monster_type.mp_cost:
        return false
        
    return true
```

### Building Control
- **Castles**: Starting position, high defense
- **Fortresses**: Extended defense network
- **Towers**: Summoning points, provide unit limit
- **Occupation Mechanic**: Moving units onto neutral/enemy buildings captures them

## 6. AI System

### Computer Opponent Logic
```gdscript
class AIController:
    func execute_turn(master: Master):
        var units = get_controlled_monsters(master)
        
        for unit in units:
            if not unit.has_acted:
                var action = decide_best_action(unit)
                execute_action(action)
                
        # Cast magic if beneficial
        var magic_action = decide_magic_usage(master)
        if magic_action:
            execute_magic(magic_action)
            
        # Summon new units if strategic
        var summon_action = decide_summoning(master)
        if summon_action:
            execute_summoning(summon_action)
```

### Help System AI
- **Pathfinding**: Optimal movement suggestions
- **Threat Assessment**: Identify dangerous enemy positions
- **Strategic Positioning**: Recommend tactical locations

## 7. Victory Conditions

### Win Conditions
1. **Territory Control**: One kingdom controls all others
2. **Master Elimination**: Defeat all player-controlled masters
3. **Time Victory**: Survive until turn limit expires (tie game)

### Loss Conditions
1. **Master Defeat**: Player's master is eliminated
2. **Territory Loss**: All controlled buildings captured
3. **Time Expiration**: Turn limit reached without victory

## 8. Resource Management

### Magic Points (MP)
- **Starting Value**: Determined by game configuration (0-100)
- **Consumption**: Summoning monsters and casting spells
- **Recovery**: Limited recovery methods (some spells)

### Unit Limits
- **Base Limit**: 1 unit (the master)
- **Tower Bonus**: +1 unit per controlled tower
- **Maximum Limit**: Theoretical maximum based on map tower count

### Experience System
- **Monster Levels**: Gain experience through combat
- **Level Benefits**: Increased HP and combat effectiveness
- **Progression**: Carry over between campaign maps

## 9. Campaign System

### Map Progression
- **Sequential Maps**: 8 maps in campaign mode
- **Monster Retention**: Surviving monsters transfer between maps
- **Recall Table**: Re-summon monsters from previous maps
- **HP Recovery**: Partial recovery between maps

### Difficulty Scaling
- **Map Complexity**: Increasingly challenging terrain layouts
- **Enemy AI**: More aggressive computer opponents
- **Resource Constraints**: Limited MP and strategic options