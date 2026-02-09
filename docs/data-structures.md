# Data Structures and Entities

This document defines all game entities and their properties based on the original manual.

## 1. Masters

There are 5 masters. Each has a unique alignment, monster roster, special magic, and guardian force.

| Master | Alignment | Guardian Force | Special Magic |
|--------|-----------|---------------|---------------|
| **Warlock** | Law | Fire | Shield (20 MP), Storm (30 MP) |
| **Sorcerer** | Law | Air | Quick (20 MP), Refresh (40 MP) |
| **Wizard** | Chaos | Earth | Stone (30 MP), Fast (50 MP) |
| **Necromancer** | Chaos | Water | Reverse (40 MP), Confuse (70 MP) |
| **Summoner** | Neutral | All four | Sonic Boom (30 MP), Tower Heal (40 MP) |

### Master Properties
- `name: String`
- `alignment: Alignment` (LAW, CHAOS, NEUTRAL)
- `guardian_force: ForceType`
- `current_mp: int`
- `max_mp: int` (configurable 0-100 at game start)
- `position: Vector2i` (hex coordinates)
- `is_player_controlled: bool`
- `has_acted_this_turn: bool`
- `controlled_buildings: Array[Building]`
- `available_monsters: Array[MonsterType]`
- `special_magic: Array[Spell]`

### Master Movement Restriction
Masters can **only** move between their own castle, fortresses, and towers. They cannot traverse regular terrain.

## 2. Monsters

### Monster Properties
- `name: String`
- `hp: int` / `max_hp: int`
- `mobility: int` (movement points per turn)
- `movement_type: MovementType` (determines terrain traversal)
- `weapon: WeaponType`
- `alignment: Alignment` (LAW, CHAOS, NEUTRAL)
- `level: int` (starts at 1, increases with experience)
- `experience: int`
- `position: Vector2i`
- `master: Master` (owner)
- `has_acted: bool` ("E" mark)
- `status_effects: Array[StatusEffect]` (sleep, stone, etc.)

### Movement Types (12 categories)

```
HIGH_SKY, SKY, FIERY_SKY, LOW_SKY,
BIG_OCEAN, SMALL_OCEAN,
BIG_LAND, SMALL_LAND, FIERY_LAND,
DUNE, BIG_TUNDRA, SMALL_TUNDRA
```

### Status Effects
- **Sleep**: Cannot act for 1 turn. Cured by Awaken spell.
- **Stone**: Cannot move for current turn. Caused by Wizard's Stone spell.
- **Confused**: Enemy controls the unit this turn. Caused by Necromancer's Confuse (level 1 only).
- **Quick**: +1 attack number. Caused by Sorcerer's Quick spell.
- **Shielded**: Increased defense. Caused by Warlock's Shield spell.
- **Fast**: Increased mobility. Caused by Wizard's Fast spell.

### Complete Monster List by Master

#### Warlock (Law) - Exclusive Monsters

| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Dragon | 40 | 5 | Fire Ball | Fiery Land | -> Dragon Lord -> Fire Dragon |
| Dragon Lord | 51 | 6 | F Press | Fiery Land | |
| Fire Dragon | 78 | 6 | F Press | Fiery Land | |
| Roamer | 33 | 5 | -- | Small Land | -> Carthage -> Caesar |
| Carthage | 44 | 6 | Spear | Small Land | |
| Caesar | 62 | 6 | Sword | Small Land | |
| Manticore | 40 | 5 | -- | Low Sky | -> Sphynx |
| Sphynx | 60 | 6 | Hellfire | Fiery Sky | |

#### Sorcerer (Law) - Exclusive Monsters

| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Dragon (ice) | 40 | 5 | C Ball | Tundra | -> Frost Dragon -> Ice Dragon |
| Frost Dragon | 51 | 6 | C Press | Tundra | |
| Ice Dragon | 88 | 6 | C Press | Tundra | |
| Soldier | 34 | 6 | -- | Small Land | -> Fighter -> Crusader |
| Fighter | 46 | 7 | Sword | Low Sky | |
| Crusader | 70 | 7 | Sword | Sky | |
| Unicorn | 33 | 6 | M Arrow | Small Land | -> Tricorn |
| Tricorn | 48 | 7 | -- | Small Land | |
| Angel | 30 | 6 | Lightning | Low Sky | -> Archangel -> Angel Knight |
| Archangel | 62 | 7 | Lightning | Low Sky | |
| Angel Knight | 60 | 8 | H Thunder | Sky | |

#### Wizard (Chaos) - Exclusive Monsters

| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Dragon | 42 | 6 | -- | Fiery Land | -> Sky Dragon -> Air Dragon |
| Sky Dragon | 48 | 7 | Fire Ball | Fiery Sky | |
| Air Dragon | 96 | 8 | Fire Ball | Fiery Land | |
| Barbarian | 34 | 5 | -- | Small Land | -> Berserker -> Mad Fighter |
| Berserker | 48 | 5 | -- | Small Land | |
| Mad Fighter | 63 | 6 | Hellfire | Small Land | |
| Griffon | 22 | 6 | -- | Low Sky | -> Hippogriffon |
| Hippogriffon | 24 | 8 | Fire Ball | Sky | |

#### Necromancer (Chaos) - Exclusive Monsters

| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Dragon | 42 | 6 | -- | Tundra | -> Dark Dragon -> Death Dragon |
| Dark Dragon | 72 | 6 | C Press | Tundra | |
| Death Dragon | 90 | 6 | C Press | Tundra | |
| Minotaur | 38 | 5 | -- | Small Land | -> Gorgon -> Sky Gorgon |
| Gorgon | 45 | 6 | M Arrow | Small Land | |
| Sky Gorgon | 55 | 7 | M Storm | Low Sky | |

#### Summoner (Neutral) - Exclusive Monsters

| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Dragon | 46 | 5 | -- | Fiery Land | -> Silver Dragon |
| Silver Dragon | 70 | 7 | C Press | Fiery Land | |
| Gold Dragon | 70 | 7 | F Press | Tundra | |
| Gorem | 30 | 4 | -- | Big Land | -> Stone Gorem -> Iron Gorem |
| Stone Gorem | 35 | 5 | -- | Big Land | |
| Iron Gorem | 40 | 5 | -- | Big Land | |

#### Shared Monsters

**Warlock + Sorcerer:**
| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Troll | 40 | 4 | -- | Big Land | -> Giant -> Colossus |
| Giant | 75 | 5 | Sword | Big Land | |
| Colossus | 110 | 6 | Fist | Big Land | |
| Rock | 30 | 10 | -- | Low Sky | |
| Phoenix | 24 | 9 | Fire Ball | Sky | |
| Mermaid | 26 | 5 | M Blast | Small Ocean | -> Siren |
| Siren | 45 | 6 | M Arrow | Small Ocean | |

**Warlock + Sorcerer + Summoner:**
| Monster | HP | Mobility | Weapon | Moving Range |
|---------|----|----------|--------|-------------|
| Serpent | 73 | 7 | -- | Big Ocean |
| Sea Dragon | 83 | 8 | -- | Big Ocean |

**Wizard + Necromancer:**
| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Wraith | 12 | 3 | Death cry | Low Sky | -> Dark Wraith -> Black Wraith |
| Dark Wraith | 24 | 4 | Death cry | Low Sky | |
| Black Wraith | 36 | 5 | Death cry | Low Sky | |
| Cyclops | 46 | 5 | -- | Big Tundra | -> Mono Giant -> Ice Giant |
| Mono Giant | 66 | 5 | Ice Sword | Big Tundra | |
| Ice Giant | 86 | 6 | Ice Sword | Big Tundra | |
| Kraken | 65 | 6 | -- | Big Ocean | -> Tentaclus |
| Tentaclus | 75 | 7 | -- | Big Ocean | |

**Wizard + Necromancer + Sorcerer:**
| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Pegasus | 30 | 7 | -- | Sky | -> Mono Pegasus |
| Mono Pegasus | 42 | 9 | -- | High Sky | |

**Necromancer + Summoner:**
| Monster | HP | Mobility | Weapon | Moving Range | Evolution |
|---------|----|----------|--------|-------------|-----------|
| Lizard Man | 30 | 5 | Sword F | Dune | -> Twin Head -> Hydra |
| Twin Head | 48 | 5 | Fire Ball | Dune | |
| Hydra | 60 | 5 | Fire Ball | Dune | |

## 3. Forces

| Force | HP | Weapon | Guardian Of | Can Be Summoned By |
|-------|-----|--------|-------------|-------------------|
| **Fire** | 100 | Fire Ball | Warlock | Warlock, Summoner |
| **Air** | 100 | C Press | Sorcerer | Sorcerer, Summoner |
| **Earth** | 100 | Hellfire | Wizard | Wizard, Summoner |
| **Water** | 100 | Fire Ball | Necromancer | Necromancer, Summoner |

> **Manual discrepancy**: The Force table in the original manual (page 30) lists Water as available to "Wizard or Summoner" and Earth as available to "Necromancer or Summoner". This contradicts the master descriptions which say Wizard's guardian is Earth and Necromancer's guardian is Water. The table above follows the **master description text**, which appears to be the thematic intent. Verify against actual gameplay.

### Force Properties
- `force_type: ForceType` (FIRE, WATER, AIR, EARTH)
- `hp: int` (fixed at 100, does not recover after battle)
- `weapon: WeaponType`
- `summoning_master: Master`
- Forces do NOT gain levels or experience
- In campaign mode, HP resets between maps

## 4. Buildings

| Type | Defense | Properties |
|------|---------|-----------|
| **Castle** | 60% (Master) | One per kingdom. Starting position. Highest defense. |
| **Fortress** | 40% (Master) | Adjacent to castle. Same defense for non-masters. |
| **Tower** | 40% (Master) | Capturable. +1 unit limit. HP regen for stationed monsters. |

### Building Properties
- `building_type: BuildingType` (CASTLE, FORTRESS, TOWER)
- `position: Vector2i`
- `owner: Master` (null if neutral)
- `kingdom_color: Color` (Blue, Red, Green, Yellow, or Light Blue for neutral)

### Ownership Rules
- Castles and fortresses start belonging to their respective kingdoms
- Towers start neutral (light blue) or may be pre-assigned on some maps
- Moving a monster onto a neutral/enemy tower and selecting "OK" captures it
- When a master is defeated, their towers become neutral

## 5. Terrain

### 13 Terrain Types

| ID | Terrain | Key Effect |
|----|---------|-----------|
| 0 | Castle | Masters only. 60% defense. |
| 1 | Fortress | Masters only. 40% defense. |
| 2 | Tower | Capturable. 40% defense. HP regen. |
| 3 | Plain | Easy movement. Low defense (20-40%). |
| 4 | Forest | Hard for non-flyers. High defense (40-60%). |
| 5 | River | Costly for non-aquatic. Aquatic 80% defense. |
| 6 | Ocean | Land units blocked. Aquatic 60-80% defense. |
| 7 | Desert | Dune types excel. Low defense generally. |
| 8 | Rocky Tracts | Hard for walkers. 50-60% defense. |
| 9 | Mountains | Very costly. 60% for Big Land. |
| 10 | Volcanoes | Fiery types only. 70% defense. |
| 11 | Swamp | Hard for giants. Aquatic defense. High Sky 60%. |
| 12 | Tundra | Tundra types excel. 70% for Small Tundra. |

### Terrain Properties
- `terrain_id: TerrainID`
- `movement_costs: Dictionary` (MovementType -> cost, -1 = impassable)
- `defense_bonuses: Dictionary` (MovementType -> percentage)
- `passable: Dictionary` (MovementType -> bool)

See `doc/manual.md` pages 25-26 for the complete defense rating tables.

## 6. Weapons

| Weapon | Used By |
|--------|---------|
| Lightning | Angel |
| H Thunder | Angel Knight |
| M Blast | Demon, Mermaid |
| M Arrow | Archdemon, Gorgon, Siren, Unicorn |
| M Storm | Greatdemon, Sky Gorgon |
| Fire Ball | Fire Dragon, Sky Dragon, Air Dragon, Phoenix, Hippogriffon, Twin Head, Hydra, Force:Fire, Force:Water |
| F Press | Dragon Lord, Fire Dragon, Gold Dragon |
| C Ball | Dragon (ice/Sorcerer) |
| C Press | Frost Dragon, Ice Dragon, Dark Dragon, Death Dragon, Silver Dragon, Force:Air |
| Spear | Carthage |
| Sword | Caesar, Fighter, Crusader, Giant, Lizard Man |
| Sword F | Lizard Man |
| Hellfire | Mad Fighter, Sphynx, Force:Earth |
| Fist | Colossus |
| Death cry | Wraith, Dark Wraith, Black Wraith |
| Ice Sword | Mono Giant, Ice Giant |

## 7. Magic Spells

### Basic Magic (all masters)

| Spell | MP | Target Type | Scope |
|-------|----|------------|-------|
| Heal All | 40 | All allies | Map-wide |
| Heal | 10 | Single ally | Single |
| Sleep | 20 | Single enemy | Single |
| Awaken | 30 | Single ally | Single |
| Warp | 30 | Single ally | Teleport between towers |
| Again | 30 | Single ally | Reactivate acted unit |
| Meteor | 60 | Area | Hexes around master |
| Stream | 80 | Area | Adjacent to target hex |
| Mind | 30 | Any single | Single |

### Special Magic

| Spell | Master | MP | Target | Effect |
|-------|--------|----|--------|--------|
| Shield | Warlock | 20 | Single ally | +Defense |
| Storm | Warlock | 30 | Any adjacent to target | Teleport 10 hexes away (random) |
| Quick | Sorcerer | 20 | Single ally | +1 Attack number |
| Refresh | Sorcerer | 40 | Single ally | Full HP recovery |
| Stone | Wizard | 30 | Single enemy | Immobilize for turn |
| Fast | Wizard | 50 | Single ally | +Mobility |
| Reverse | Necromancer | 40 | Global | Reverse time flow |
| Confuse | Necromancer | 70 | Single enemy (lv1) | Take control |
| Sonic Boom | Summoner | 30 | All (not in buildings) | -5 HP max |
| Tower Heal | Summoner | 40 | All allies in towers | +10-20 HP |

## 8. Game State

- `current_turn: int` (increments when all 4 players finish)
- `current_player: int` (0=Blue, 1=Red, 2=Green, 3=Yellow)
- `time_of_day: TimeOfDay` (MORNING, DAYTIME, EVENING, NIGHT - cycles per turn)
- `game_mode: GameMode` (CAMPAIGN, MAP)
- `players: Array[Master]`
- `all_units: Array[Monster]`
- `all_buildings: Array[Building]`
- `map_data: MapData`

### Map Data
- `map_name: String`
- `map_size: Vector2i`
- `hex_grid: Array[TerrainType]` (2D flattened)
- `building_positions: Dictionary` (Vector2i -> Building)
- `starting_positions: Dictionary` (kingdom index -> Vector2i)
