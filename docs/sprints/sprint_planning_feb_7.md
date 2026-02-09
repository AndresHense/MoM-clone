# Project Backlog - Master of Monsters (Hexa-2)

**Last updated**: Feb 7, 2026
**Source of truth**: `doc/manual.md` (original game manual)
**Design docs**: `docs/` (architecture, systems, data structures, implementation guide)

---

## What's Already Implemented

| Component | File | What it does |
|-----------|------|-------------|
| GameStateManager | `scripts/game_state_manager.gd` | Autoload singleton. State/Turn/Phase enums. Transitions with validation. Save/load JSON. Reset. Turn number tracking. |
| InputComponent | `scripts/input_component.gd` | Keyboard + gamepad input. Emits movement signals. Zigzag hex movement. |
| MovementComponent | `scripts/movement_component.gd` | Hex grid movement. Camera scrolling. Neighbor delta caching. Test injection. |
| ActionPopupComponent | `scripts/action_popup_component.gd` | 6-button popup (2x3 grid). Keyboard/gamepad nav. Emits popup_opened and turn_ended. |
| BorderComponent | `scripts/border_component.gd` | Hex border rendering around player position. |

---

## Git Workflow

- **Feature branch**: `feature-MoM-{ID}-{description}` (branched from master)
- **Commit branch**: `MoM-{ID}-{description}` (branched from feature, merged back after commit)
- **TDD**: Write failing tests first, then implement, then verify all tests pass
- **After each commit**: Stop and ask user how to continue
- **After feature complete**: Ask user before merging to master
- **Next MoM number**: 15

---

## Feature 1: Terrain System ✅ COMPLETED

**Priority**: P1 (foundation for everything else)
**Depends on**: Nothing
**Reference**: `docs/game-systems.md` sections 3-4, `docs/data-structures.md` section 5
**Completed**: MoM-14 (merged to master)

The game has 13 terrain types and 12 movement types. Each combination has a movement cost (or impassable) and a defense bonus percentage. This data drives movement range calculation, pathfinding, and combat.

### T1.1 Define terrain and movement type enums

Create `scripts/terrain_data.gd` with:
- `enum TerrainType` with all 13 terrains: CASTLE, FORTRESS, TOWER, PLAIN, FOREST, RIVER, OCEAN, DESERT, ROCKY_TRACTS, MOUNTAINS, VOLCANOES, SWAMP, TUNDRA
- `enum MovementType` with all 12 types: HIGH_SKY, SKY, FIERY_SKY, LOW_SKY, BIG_OCEAN, SMALL_OCEAN, BIG_LAND, SMALL_LAND, FIERY_LAND, DUNE, BIG_TUNDRA, SMALL_TUNDRA

Tests: Verify enum values exist and are distinct.

### T1.2 Implement movement cost table

Add a static function `get_movement_cost(terrain: TerrainType, movement_type: MovementType) -> int` that returns the cost to traverse a terrain for a given movement type. Return -1 for impassable combinations.

Data source: `doc/manual.md` pages 23-24 (movement cost tables). Flying types generally cost 1 for most terrains. Land types vary. Ocean types can't traverse land. Etc.

Tests: Verify costs for representative combinations (a flyer on plain, a land unit on ocean, a fiery type on volcano, etc). Test impassable returns -1.

### T1.3 Implement defense rating table

Add a static function `get_defense_rating(terrain: TerrainType, movement_type: MovementType) -> int` that returns the defense percentage (0-100). Return -1 for impassable terrain (monster can't be there).

Data source: `doc/manual.md` pages 25-26 (defense rating tables). Masters get 60% in castle, 40% in tower/fortress.

Tests: Verify defense values for key combinations. Verify impassable terrains return -1.

### T1.4 Implement terrain passability check

Add `is_passable(terrain: TerrainType, movement_type: MovementType) -> bool`. This is derived from the movement cost table (cost == -1 means impassable).

Tests: Land units cannot enter ocean. Flyers can enter most terrain. Fiery types can enter volcanoes. Aquatic units cannot traverse mountains. Etc.

---

## Feature 2: Entity Data Model

**Priority**: P1
**Depends on**: Feature 1 (terrain enums, movement types)
**Reference**: `docs/data-structures.md` sections 1-4, 6-7

Define the core game entities as GDScript resources or classes. No game logic yet, just the data model.

### T2.1 Define alignment and weapon enums ✅ DONE (MoM-15)

Create `scripts/enums.gd` (or add to existing) with:
- `enum Alignment { LAW, CHAOS, NEUTRAL }`
- `enum WeaponType` with all weapons: NONE, LIGHTNING, H_THUNDER, M_BLAST, M_ARROW, M_STORM, FIRE_BALL, F_PRESS, C_BALL, C_PRESS, SPEAR, SWORD, SWORD_F, HELLFIRE, FIST, DEATH_CRY, ICE_SWORD
- `enum ForceType { FIRE, WATER, AIR, EARTH }`
- `enum MasterType { WARLOCK, SORCERER, WIZARD, NECROMANCER, SUMMONER }`
- `enum BuildingType { CASTLE, FORTRESS, TOWER }`
- `enum StatusEffect { SLEEP, STONE, CONFUSED, QUICK, SHIELDED, FAST }`

Tests: Enum values exist and are distinct.

### T2.2 Define monster data resource ✅ DONE (MoM-15)

Create `scripts/monster_data.gd` as a Resource class with static monster definitions:
- `name: String`
- `base_hp: int`
- `mobility: int`
- `movement_type: MovementType`
- `weapon: WeaponType`
- `alignment: Alignment`
- `evolves_to: String` (empty if no evolution)

Include a static dictionary with all ~80 monster definitions from `docs/data-structures.md` section 2.

Tests: Verify a sample of monsters have correct stats. Verify all evolution chains are valid (evolves_to points to an existing monster or is empty).

### T2.3 Define monster instance class ✅ DONE (MoM-15)

Create `scripts/monster.gd` for a live in-game monster:
- `data: MonsterData` (reference to static definition)
- `hp: int` / `max_hp: int`
- `level: int`
- `experience: int`
- `position: Vector2i`
- `owner_index: int` (kingdom 0-3)
- `has_acted: bool`
- `status_effects: Array[StatusEffect]`

Tests: Create a monster instance from data. Verify HP defaults to base_hp. Verify has_acted starts false.

### T2.4 Define master data and instance ✅ DONE (MoM-15)

Create `scripts/master.gd`:
- `master_type: MasterType`
- `alignment: Alignment`
- `guardian_force: ForceType`
- `current_mp: int` / `max_mp: int`
- `position: Vector2i`
- `is_player_controlled: bool`
- `has_acted_this_turn: bool`
- `available_monster_names: Array[String]` (which monsters this master can summon)
- `special_magic: Array[Dictionary]` (spell name + MP cost)

Include a static function that returns the default configuration for each MasterType.

Tests: Verify each master type has correct alignment, guardian force, and special magic. Verify Warlock's available monsters include Dragon, Roamer, Manticore, Troll, Rock, Phoenix, Mermaid, Serpent.

### T2.5 Define master-to-monster assignment table ✅ DONE (MoM-15)

Create the complete mapping of which monsters each master can summon, from `docs/data-structures.md` section 2 (Monster List by Master).

This includes:
- Exclusive monsters per master
- Shared monsters (Warlock+Sorcerer, Wizard+Necromancer, etc.)

Tests: Warlock can summon Dragon but not Barbarian. Necromancer can summon Wraith but not Troll. Summoner can summon Lizard Man and Gorem. Shared monsters appear in correct master lists.

**Note**: Implementation completed in T2.4 as part of master configuration.

### T2.6 Define building entity ✅ DONE (MoM-15)

Create `scripts/building.gd`:
- `building_type: BuildingType`
- `position: Vector2i`
- `owner_index: int` (-1 for neutral)

Tests: Create buildings, verify neutral state, verify ownership can change.

### T2.7 Define force entity ✅ DONE (MoM-15)

Create `scripts/force.gd`:
- `force_type: ForceType`
- `hp: int` (starts at 100)
- `weapon: WeaponType`
- `owner_index: int`

Include static data for which masters can summon which forces.

Tests: Fire force has 100 HP and Fire Ball weapon. Warlock can summon Fire. Summoner can summon all four. Wizard can summon Earth but not Fire.

---

## Feature 3: Magic Spell Definitions ✅ COMPLETED

**Priority**: P1
**Depends on**: Feature 2 (enums)
**Reference**: `docs/data-structures.md` section 7, `docs/game-systems.md` section 5

### T3.1 Define spell data ✅ DONE (MoM-15)

Create `scripts/spell_data.gd` with all 19 spells (9 basic + 10 special):
- `name: String`
- `mp_cost: int`
- `target_type: String` (single_ally, single_enemy, all_allies, area, global, any_single)
- `is_special: bool`
- `master_type: MasterType` (null for basic spells)
- `description: String`

Tests: Heal costs 10 MP and targets single_ally. Meteor costs 60 MP and targets area. Shield is special and belongs to Warlock. All 5 masters have exactly 2 special spells.

---

## Feature 4: Turn System and Kingdom Rotation

**Priority**: P1
**Depends on**: Feature 2 (master entity)
**Reference**: `docs/game-systems.md` section 1, `docs/architecture-overview.md`

Wire up GameStateManager with the actual kingdom rotation and time-of-day cycling.

### T4.1 Implement kingdom rotation ✅ DONE (MoM-15)

Extend GameStateManager with:
- `current_kingdom: int` (0=Blue, 1=Red, 2=Green, 3=Yellow)
- `advance_kingdom()`: Move to next kingdom. When Yellow finishes, advance turn number and cycle back to Blue.
- Signal: `kingdom_changed(old_kingdom, new_kingdom)`

Tests: Starting kingdom is Blue (0). After 4 advances, turn number increments. Kingdom cycles correctly.

### T4.2 Implement time of day ✅ DONE (MoM-15)

Extend GameStateManager with:
- `enum TimeOfDay { MORNING, DAYTIME, EVENING, NIGHT }`
- `current_time_of_day: TimeOfDay`
- Time advances once per full turn (after all 4 kingdoms play)
- Signal: `time_of_day_changed(old_time, new_time)`

Tests: Time starts at MORNING. After turn 1 completes it's DAYTIME. After 4 turns it cycles back to MORNING.

### T4.3 Implement start-of-turn effects hook

Add a method `start_kingdom_turn(kingdom: int)` that:
- Resets `has_acted` flag on all monsters owned by this kingdom
- (Later: applies tower healing - can stub for now)
- Signal: `kingdom_turn_started(kingdom)`

Tests: All monsters of current kingdom have has_acted = false after start_kingdom_turn. Monsters of other kingdoms are unaffected.

### T4.4 Implement end turn flow

Wire the END command from ActionPopupComponent to:
1. Call `advance_kingdom()`
2. If new turn started, advance time of day
3. Call `start_kingdom_turn()` for the new kingdom

Tests: Pressing END advances to next kingdom. After 4 ENDs, turn number increments and time advances.

---

## Feature 5: Hex Map and Terrain Grid

**Priority**: P1
**Depends on**: Feature 1 (terrain data)
**Reference**: `docs/data-structures.md` section 8 (Map Data)

### T5.1 Create map data structure

Create `scripts/map_data.gd`:
- `map_name: String`
- `map_size: Vector2i`
- `terrain_grid: Array` (2D flattened, stores TerrainType per hex)
- `get_terrain(pos: Vector2i) -> TerrainType`
- `is_valid_hex(pos: Vector2i) -> bool`
- `building_positions: Dictionary` (Vector2i -> Building)
- `starting_positions: Dictionary` (kingdom_index -> Vector2i)

Tests: Create a small test map. Verify terrain lookup. Verify out-of-bounds returns invalid. Verify buildings are at correct positions.

### T5.2 Create a test map

Create a small hardcoded map (e.g. 10x10) with varied terrain for testing purposes. Include at least: 1 castle, 1 fortress, 2 towers, plains, forest, ocean, mountains.

Tests: Map loads. All expected terrain types present. Buildings at expected positions.

---

## Feature 6: Movement Range Calculation

**Priority**: P1
**Depends on**: Feature 1 (terrain costs), Feature 5 (map grid)
**Reference**: `docs/game-systems.md` section 3

### T6.1 Implement BFS movement range

Create `scripts/movement_range.gd` with:
- `calculate_range(map: MapData, start: Vector2i, mobility: int, movement_type: MovementType) -> Dictionary`
- Returns Dictionary of `Vector2i -> int` (reachable hex -> remaining movement points)
- Uses BFS with terrain movement costs
- Respects impassable terrain

Tests: A monster with mobility 5 on all-plains map can reach hexes within 5 steps. A land monster cannot cross ocean. A flyer ignores most terrain costs. Impassable hexes are excluded.

### T6.2 Implement unit collision blocking

Movement range should not allow moving through hexes occupied by enemy units. Friendly units can be passed through but not stopped on (except buildings).

Tests: Enemy unit blocks path. Friendly unit allows pass-through. Cannot stop on a hex occupied by any unit (except buildings).

---

## Feature 7: Unit Selection and Context Menus

**Priority**: P1
**Depends on**: Feature 6 (movement range), Feature 2 (entities)
**Reference**: `docs/game-systems.md` section 1 (Player Turn Flow), `docs/architecture-overview.md`

### T7.1 Implement unit selection

When cursor is on a hex with a friendly monster and player presses C:
- If no adjacent enemy: show context menu with **Move**
- If adjacent enemy exists: show context menu with **Move** and **Fight**

Tests: Selecting own monster with no enemies shows Move only. Selecting own monster adjacent to enemy shows Move + Fight. Selecting enemy monster does nothing. Selecting empty hex does nothing.

### T7.2 Implement movement mode

After selecting Move:
- Display movement range (from Feature 6)
- Player moves cursor within range
- Press C to confirm move
- Monster moves to target hex
- Monster gets `has_acted = true` ("E" mark)

Tests: Monster moves to valid hex. Monster cannot move outside range. Monster gets E mark after moving. Monster with E mark cannot be selected again.

### T7.3 Implement post-move context menu

After moving adjacent to an enemy, show:
- **OK**: Confirm position (and capture tower if applicable)
- **Fight**: Select adjacent enemy to attack
- **Return**: Undo move, monster returns to previous position

After moving with no adjacent enemy, show:
- **OK**: Confirm position

Tests: OK confirms and marks acted. Return undoes move (monster returns, no E mark). Fight opens target selection.

### T7.4 Implement tower occupation

When a monster confirms position (OK) on a neutral or enemy tower:
- Tower ownership changes to the monster's kingdom
- "OCCUPATION" message displayed

Tests: Moving onto neutral tower and pressing OK captures it. Tower owner changes. Tower color changes.

---

## Feature 8: Combat System

**Priority**: P1
**Depends on**: Feature 7 (unit selection), Feature 1 (defense ratings)
**Reference**: `docs/game-systems.md` section 4

### T8.1 Implement attack range selection

After choosing Fight and selecting a target:
- Show S (Short) and L (Long) range options
- Available options depend on monster's weapon type (some only have S, some have both)

Tests: Monster with no weapon can only use S. Monster with ranged weapon can use S or L.

### T8.2 Implement combat success rate calculation

`calculate_success_rate(attacker, defender, terrain, time_of_day) -> int`

Factors:
- Terrain defense rating of defender's hex
- Time of day modifier (Law bonus during Daytime, Chaos bonus at Night)
- Level difference between attacker and defender

Tests: Higher terrain defense = lower success rate. Law monster has advantage during Daytime. Higher level attacker has better success rate.

### T8.3 Implement damage resolution

After success rate is calculated:
- Determine if attack hits (random roll vs success rate)
- Calculate damage
- Apply damage to defender
- If defender HP <= 0, defender dies (remove from game)
- Apply experience to attacker

Tests: Successful hit reduces defender HP. Zero HP kills defender. Attacker gains experience.

### T8.4 Implement battle screen UI

Show battle screen with:
- Attacker and defender names, levels, HP bars
- Kingdom colors
- Success rate percentage
- Animated combat sequence (can start simple)

Tests: Battle screen displays correct info. HP bars update after combat. Screen closes after resolution.

---

## Feature 9: Magic System

**Priority**: P1
**Depends on**: Feature 3 (spell data), Feature 4 (turn system), Feature 2 (entities)
**Reference**: `docs/game-systems.md` section 5

### T9.1 Implement magic command flow

From Command Window, selecting MAGIC:
- Show list of available spells with MP costs
- Spells the master can't afford are grayed out
- Player selects spell, then selects target (varies by spell)
- Deduct MP, apply effect
- Set `magic_used_this_turn = true`

Restriction: Only one spell per turn total.

Tests: Cannot cast if already cast this turn. Cannot cast if insufficient MP. MP deducted on cast. Flag prevents second cast.

### T9.2 Implement basic healing spells

- **Heal** (10 MP): Increase one ally monster's HP (not exceeding max)
- **Heal All** (40 MP): Increase all ally monsters' HP
- **Refresh** (Sorcerer special, 40 MP): Fully recover one ally monster's HP

Tests: Heal increases HP but not beyond max. Heal All affects all owned monsters. Refresh sets HP to max_hp.

### T9.3 Implement status effect spells

- **Sleep** (20 MP): Target enemy monster sleeps for 1 turn (cannot act)
- **Awaken** (30 MP): Wake up a sleeping ally
- **Stone** (Wizard, 30 MP): Immobilize enemy for turn
- **Confuse** (Necromancer, 70 MP): Control enemy level-1 monster
- **Quick** (Sorcerer, 20 MP): +1 attack for ally
- **Shield** (Warlock, 20 MP): +defense for ally
- **Fast** (Wizard, 50 MP): +mobility for ally

Tests: Sleep prevents acting. Awaken removes sleep. Stone prevents movement. Each buff applies correct status effect.

### T9.4 Implement area and utility spells

- **Meteor** (60 MP): Damage monsters in hexes around master (allies and enemies)
- **Stream** (80 MP): Damage monsters adjacent to target hex (allies and enemies)
- **Mind** (30 MP): Damage single monster's HP
- **Warp** (30 MP): Teleport ally between owned towers
- **Again** (30 MP): Reactivate an acted monster (remove E mark)
- **Storm** (Warlock, 30 MP): Move monster to random hex 10 away
- **Reverse** (Necromancer, 40 MP): Reverse time flow direction
- **Sonic Boom** (Summoner, 30 MP): -5 HP to all monsters not in buildings
- **Tower Heal** (Summoner, 40 MP): +10-20 HP to all allies in towers

Tests: Meteor damages nearby monsters. Warp moves monster between towers. Again removes E mark. Area spells hit both allies and enemies.

---

## Feature 10: Summoning System

**Priority**: P1
**Depends on**: Feature 2 (entities, monster-master table), Feature 5 (map/buildings)
**Reference**: `docs/game-systems.md` section 6

### T10.1 Implement summon command flow

From Command Window, selecting SUMMON:
- Check master is adjacent to a castle, fortress, or tower they own
- Show list of available monsters for this master type
- Player selects monster
- Deduct MP cost
- Monster appears at the building hex

Tests: Cannot summon if master not adjacent to own building. Monster appears at building position. MP deducted.

### T10.2 Implement unit limit enforcement

Unit limit = number of controlled towers + 1.
Cannot summon if at unit limit.

Tests: With 2 towers, can have 3 monsters max. Cannot summon a 4th. Capturing a tower increases limit. Losing a tower doesn't kill excess units but prevents new summons.

---

## Feature 11: Force System

**Priority**: P2
**Depends on**: Feature 2 (force entity), Feature 8 (combat)
**Reference**: `docs/game-systems.md` section 7

### T11.1 Implement force summoning

From Command Window, selecting FORCE:
- Cursor must be on an enemy monster
- Summon the master's guardian force to attack that enemy
- Force fights the enemy (uses combat system)
- Force HP does not recover after battle
- When force HP reaches 0, it's lost for the rest of the game
- One force summon per turn

Tests: Force attacks selected enemy. Force HP persists between uses. Force with 0 HP cannot be summoned again. Only one force per turn.

---

## Feature 12: Game Configuration Screen

**Priority**: P2
**Depends on**: Feature 2 (masters), Feature 5 (map)
**Reference**: `docs/game-systems.md` section 14

### T12.1 Map and master selection

Before gameplay begins:
- Select map
- For each kingdom (Blue, Red, Green, Yellow): choose Player or Computer
- Select master type for each kingdom
- Set Magic Power per player (0-100)

Tests: All 5 masters can be selected. MP configurable 0-100. At least one player kingdom required.

---

## Feature 13: Victory and Defeat Conditions

**Priority**: P2
**Depends on**: Feature 8 (combat), Feature 4 (turn system)
**Reference**: `docs/game-systems.md` section 10

### T13.1 Implement game over detection

Game ends when:
1. One kingdom conquers all others
2. A player-controlled master is defeated by a computer
3. Turn limit reached (tie)

When a master is defeated:
- All their towers become neutral
- All their monsters die

Tests: Defeating last enemy master triggers victory. Player master dying triggers game over. Master defeat neutralizes towers and kills monsters.

---

## Feature 14: Experience and Evolution

**Priority**: P2
**Depends on**: Feature 8 (combat), Feature 2 (monster data)
**Reference**: `docs/data-structures.md` section 2

### T14.1 Implement experience gain

Monsters gain experience from combat. Level thresholds vary per monster type.

Tests: Monster gains XP after combat. Monster levels up at threshold. Level increases HP and combat stats.

### T14.2 Implement monster evolution

At certain levels, monsters evolve into stronger forms (follow evolution chains from data-structures.md).

Tests: Dragon evolves at correct level. Stats update to evolved form. Evolution chain is correct (Dragon -> Dragon Lord -> Fire Dragon for Warlock).

---

## Feature 15: AI System

**Priority**: P3
**Depends on**: Features 6-11 (gameplay systems)
**Reference**: `docs/game-systems.md` sections 9, 1

### T15.1 Basic computer turn AI

Computer-controlled kingdoms take their turn automatically:
- Move monsters toward objectives (enemy towers, enemy master)
- Attack when advantageous
- Summon when resources allow
- Use magic when beneficial
- End turn when done

### T15.2 Help command

The Help command provides AI movement suggestions for player-controlled kingdoms.

---

## Feature 16: Campaign System

**Priority**: P3
**Depends on**: Feature 13 (victory), Feature 14 (evolution)
**Reference**: `docs/game-systems.md` section 13

### T16.1 Implement 8-map campaign progression

- Surviving monsters carry over between maps
- Recall Table available from map 2+
- Force HP resets between maps
- Experience carries over

---

## Feature 17: UI Polish

**Priority**: P3
**Depends on**: Core features

### T17.1 Minimap

Full map overview with current view indicator and unit positions.

### T17.2 Kingdom status bar

Show per-kingdom: MP, Tower count, Monster count, current master info.

### T17.3 Unit info display

Show monster details when cursor hovers: name, level, HP, movement type, weapon.

### T17.4 Battle screen animations

Animated combat with attack effects per weapon type.

---

## Dependency Graph

```
Feature 1: Terrain System
    └─> Feature 5: Hex Map
    └─> Feature 6: Movement Range (also needs F5)
    └─> Feature 8: Combat (also needs F7)

Feature 2: Entity Data Model (needs F1 enums)
    └─> Feature 4: Turn System
    └─> Feature 7: Unit Selection (also needs F6)
    └─> Feature 10: Summoning (also needs F5)
    └─> Feature 11: Force System (also needs F8)

Feature 3: Spell Definitions (needs F2 enums)
    └─> Feature 9: Magic System (also needs F4)

Feature 4: Turn System
    └─> Feature 13: Victory Conditions (also needs F8)

Feature 8: Combat
    └─> Feature 14: Experience/Evolution (also needs F2)

Features 6-11 (all gameplay)
    └─> Feature 15: AI System

Feature 13 + 14
    └─> Feature 16: Campaign
```

## Recommended Implementation Order

1. **Feature 1** (Terrain) - pure data, no dependencies
2. **Feature 2** (Entities) - pure data, needs F1 enums only
3. **Feature 3** (Spells) - pure data, needs F2 enums only
4. **Feature 5** (Map) - needs F1
5. **Feature 4** (Turn System) - needs F2
6. **Feature 6** (Movement Range) - needs F1 + F5
7. **Feature 7** (Unit Selection) - needs F6 + F2
8. **Feature 8** (Combat) - needs F7 + F1
9. **Feature 10** (Summoning) - needs F2 + F5
10. **Feature 9** (Magic) - needs F3 + F4
11. **Feature 11** (Force) - needs F2 + F8
12. **Feature 12** (Config Screen) - needs F2 + F5
13. **Feature 13** (Victory) - needs F8 + F4
14. **Feature 14** (Evolution) - needs F8 + F2
15. **Feature 15** (AI) - needs everything
16. **Feature 16** (Campaign) - needs F13 + F14
17. **Feature 17** (UI Polish) - anytime after core features
