# Master of Monsters - Development Documentation

Technical documentation for implementing Master of Monsters in Godot 4.6, based on the original game manual (`doc/manual.md`).

## Documentation Structure

### 1. [Architecture Overview](./architecture-overview.md)
- Core game loop (Configuration -> Turn Loop -> Game Over)
- Free-form player turn flow (no sequential phases)
- Game states (Map View, Command Window, Battle, etc.)
- Screen layout (map screen indicators, battle screen)
- Signal-based component architecture

### 2. [Game Systems and Mechanics](./game-systems.md)
- Turn system with kingdom rotation (Blue -> Red -> Green -> Yellow)
- Command Window system (Summon, Call, Magic, Force, Table, Help, Set Up, End)
- Hex grid movement with 12 movement types and 13 terrain types
- Combat system with two initiation paths and S/L range selection
- Complete magic system (9 basic + 10 special spells with MP costs)
- Summoning rules and force system
- Victory/defeat conditions
- Building mechanics and resource management

### 3. [Data Structures and Entities](./data-structures.md)
- Master definitions (5 masters with alignments, forces, magic)
- Complete monster database (~80 monsters with HP, mobility, weapons, evolution chains)
- Monster-to-master assignment tables
- Force entity data
- Building types and ownership rules
- Terrain system (13 types with defense ratings)
- Weapon list and magic spell tables

### 4. [Technical Implementation Guide](./implementation-guide.md)
- Current project structure (what exists vs what's planned)
- Architecture patterns (signals, test injection, fake objects)
- Recommended implementation order (7 phases)
- Testing strategy with GUT

## Source Material

All documentation is derived from `doc/manual.md`, which contains the complete original game manual. When in doubt, the manual is the source of truth.

### Known Manual Discrepancy
The Force assignment table on page 30 contradicts the master description text regarding Water/Earth force assignments for Wizard and Necromancer. See notes in `data-structures.md` and `game-systems.md`.
