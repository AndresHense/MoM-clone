# Game Systems and Mechanics

## 1. Turn-Based System

### Turn Order
- **Sequential by kingdom**: Blue -> Red -> Green -> Yellow
- Each kingdom's turn is called a **phase**
- A **turn** is one complete round where all four kingdoms finish their phases
- **Turn counter** tracks overall game progress

### Time of Day
Time cycles every turn through four increments that affect monster combat capabilities:
1. **Morning**
2. **Daytime** - Law monsters gain combat advantage
3. **Evening**
4. **Night** - Chaos monsters gain combat advantage

Neutral monsters are unaffected by time of day.

### Player Turn Flow (Free-Form Actions)

**IMPORTANT**: The original game does NOT use sequential phases. During their turn, a player can freely perform actions in any order:

1. **Select a unit** with the cursor and press C to open its context menu:
   - If no enemy is adjacent: shows **Move**
   - If enemy is adjacent: shows **Move** or **Fight**
2. **After moving** adjacent to an enemy, a new menu appears: **OK**, **Fight**, or **Return**
3. **Open the Command Window** (A button) at any time for global actions: SUMMON, CALL, MAGIC, FORCE, TABLE, HELP, SET UP
4. **End the turn** by selecting the **End** command from the Command Window

Units that have completed their action receive an **"E" mark** and cannot act again that turn.

### Start of Turn Effects
- Unit action flags are reset (remove "E" marks)
- Monsters stationed in towers recover a small amount of HP

## 2. Command Window System

The Command Window (opened with A button) is the central menu for all global actions:

| Command   | Description |
|-----------|-------------|
| **Summon** | Summon a new monster at a castle/fortress/tower adjacent to your master |
| **Call**   | Recall Table - re-summon monsters from previous campaign maps (campaign mode only, from map 2 onward) |
| **Magic**  | Cast a spell (one spell per turn). Costs MP. Cannot target masters directly. |
| **Force**  | Summon an elemental force to attack an enemy monster (once per turn). Costs MP. |
| **Table**  | View game statistics - alive monsters, their status, and action state. No gameplay effect. |
| **Help**   | AI-guided movement suggestions. The computer moves the cursor to a suggested position. Accept with C or override manually. |
| **Set Up** | Sub-menu with: **Save** (save game), **Player** (change player/computer control, map mode only), **Speed** (battle animation speed: Slow/Real/Fast), **Music** (change BGM per kingdom) |
| **End**    | Finish your turn. Advances to next kingdom. |

## 3. Hex Grid Movement System

### Grid Layout
- **Pointy-top hexagons**: standard hex grid orientation
- **Coordinate system**: displayed as K=value in the original game
- **Neighbor calculation**: six directions of movement

### Movement Rules
- Select a monster with cursor, press C, select "Move"
- The screen highlights the **movement range** (reachable hexes). Area beyond it changes to monotone.
- Set cursor on target hex, press C to confirm
- Movement range is determined by the monster's **mobility** stat and **terrain movement costs**
- Each monster has a **movement type** (moving range) that determines which terrains it can traverse and at what cost

### Movement Types (Moving Range)
From the manual, these are the 12 movement categories:

| Movement Type | Description | Example Monsters |
|--------------|-------------|------------------|
| High Sky | Highest altitude flyers | Mono Pegasus |
| Sky | Standard flyers | Angel Knight, Crusader, Phoenix |
| Fiery Sky | Fire-based flyers | Sky Dragon, Sphynx |
| Low Sky | Low-altitude flyers | Angel, Demon, Wraith, Rock, Griffon |
| Big Ocean | Large aquatic | Kraken, Tentaclus, Serpent, Sea Dragon |
| Small Ocean | Small aquatic | Mermaid, Siren |
| Big Land | Large ground units | Troll, Giant, Colossus, Gorem |
| Small Land | Standard ground units | Roamer, Barbarian, Soldier, Unicorn, Minotaur |
| Fiery Land | Fire-resistant ground | Fire Dragon, Dragon Lord, Air Dragon |
| Dune | Desert-adapted | Lizard Man, Twin Head, Hydra |
| Big Tundra | Large cold-adapted | Cyclops, Mono Giant, Ice Giant |
| Small Tundra | Small cold-adapted | (see defense table - shares traits with Small Ocean) |

### Terrain Types (13 total)

| Terrain | Key Properties |
|---------|---------------|
| **Castle** | Kingdom starting position. Highest defense. Masters can occupy. |
| **Fortress** | Adjacent to castles. Defense as high as castle. Masters can occupy. |
| **Tower** | Capturable. Provides +1 unit limit. Monsters recover HP while stationed. Color indicates owner (light blue = neutral). |
| **Plain** | Easy movement for non-aquatic. Very low defense. |
| **Forest** | Difficult for non-flyers. High defense. |
| **River/Fjord** | Costly for non-aquatic. Aquatic monsters get high defense. |
| **Ocean** | Impassable for land walkers. Aquatic excel. |
| **Desert** | Difficult except for reptilian (Dune type). Low defense generally. |
| **Rocky Tracts** | Difficult for walkers. High defense (hiding places). |
| **Mountains** | Very costly. High defense for giants/reptilians. |
| **Volcanoes** | Only fire-breathing (Fiery Land/Sky) can traverse. High defense for them. |
| **Swamp** | Difficult for giants (Big Land). High defense for aquatic. |
| **Tundra** | Ice-covered flat land. Ice-breathing monsters (tundra types) excel. |

## 4. Combat System

### Initiating Combat
There are **two ways** to attack an enemy monster:

1. **Adjacent at start of turn**: If an enemy is already adjacent to your monster at the start of your turn, press C to open a menu with "Move" or "Fight".
2. **Move then fight**: Move your monster adjacent to an enemy. A new menu appears with "OK", "Fight", or "Return".
   - **OK**: Confirm position (also used for tower occupation)
   - **Fight**: Select an adjacent enemy to attack
   - **Return**: Undo the move, monster returns to previous position

### Attack Range Selection
After selecting a target, choose attack method:
- **S (Short range)**: Melee/close-quarters
- **L (Long range)**: Ranged attack

Not all monsters have both options. The available range depends on the monster's weapon type.

### Combat Resolution
Factors affecting combat:
- **Attack success rate**: Significantly affected by landscape type and time of day
- **Monster level**: Experience levels increase combat effectiveness
- **Terrain defense bonus**: Per the defense ratings table (see manual pages 25-26)
- **Time of day modifier**: Law/Chaos alignment affects strength at different times

When a monster's HP reaches 0, it dies.

### Defense Rating System

Defense percentages vary by movement type and terrain. Key patterns:
- **Masters**: 60% in castle, 40% in tower/fortress, cannot be on other terrain
- **Sky/High Sky types**: Uniform 30% on most terrain, cannot enter some
- **Aquatic types**: 60-80% in water, very low (25%) on land
- **Big Land types**: 60% in rocky/mountain terrain, 20% on plains/swamp
- **Small Land types**: 60% in castle/tower/fortress/plain, versatile
- **Fiery types**: 70% in volcanoes, moderate elsewhere
- **Dune types**: 60% on most terrain, 20% on tundra

"--" in the defense table means the terrain is **impassable** for that movement type.

See `doc/manual.md` pages 25-26 for the complete defense ratings tables.

## 5. Magic System

### General Rules
- Each master can cast **one spell per turn** (only one use of magic total, not one of each spell)
- Spells cost **MP (Magic Points)** from the master's pool
- Magic **cannot** be used for fighting between masters directly
- Both basic magic (all masters) and special magic (master-specific) exist

### Basic Magic (Available to all 5 masters)

| Spell | MP Cost | Target | Effect |
|-------|---------|--------|--------|
| **Heal All** | 40 | All ally monsters | Increases HP by 1-10x (not exceeding max) |
| **Heal** | 10 | One ally monster | Increases HP to some extent (not exceeding max) |
| **Sleep** | 20 | One enemy monster | Makes monster sleep for 1 turn |
| **Awaken** | 30 | One ally monster | Wakes up a sleeping monster |
| **Warp** | 30 | One ally monster | Teleports monster between your towers |
| **Again** | 30 | One ally monster | Reactivates a monster whose action already ended this turn |
| **Meteor** | 60 | Area around master | Comets fall in hexes around the master, reduce HP of hit monsters (ally or enemy) |
| **Stream** | 80 | Area (hex neighbors) | Reduces HP of any monster in hexes adjacent to designated hex (ally or enemy) |
| **Mind** | 30 | Any single monster | Reduces HP by attacking mental willpower |

### Special Magic by Master

**Warlock:**
| Spell | MP | Effect |
|-------|----|--------|
| Shield | 20 | Increases defense rating of one ally monster |
| Storm | 30 | Moves any monster from hex adjacent to designated hex to a random point 10 hexes away |

**Sorcerer:**
| Spell | MP | Effect |
|-------|----|--------|
| Quick | 20 | Adds one to attack numbers of one ally monster |
| Refresh | 40 | Fully recovers HP of one ally monster |

**Wizard:**
| Spell | MP | Effect |
|-------|----|--------|
| Stone | 30 | Renders one enemy monster motionless for the turn |
| Fast | 50 | Increases mobility of one ally monster |

**Necromancer:**
| Spell | MP | Effect |
|-------|----|--------|
| Reverse | 40 | Reverses the time flow during gameplay |
| Confuse | 70 | Control one enemy monster at level 1 as your own during your turn |

**Summoner:**
| Spell | MP | Effect |
|-------|----|--------|
| Sonic Boom | 30 | Reduces HP (up to 5) of all monsters outside castles/fortresses/towers (ally or enemy) |
| Tower Heal | 40 | Increases HP of all ally monsters in towers by 10-20 (not exceeding max) |

## 6. Summoning System

### Rules
- Can only summon at a **castle, fortress, or tower** adjacent to where your master is located
- Which monsters are available depends on **which master you control**
- Summoning costs **MP**
- **Unit limit**: You can only have as many monsters as the number of towers you control + 1. More towers = more units.
- Summoned monsters appear at the building hex

### Monster Availability by Master

| Master | Alignment | Exclusive Monsters | Shared Monsters |
|--------|-----------|-------------------|-----------------|
| **Warlock** | Law | Dragon->Fire Dragon, Roamer->Caesar, Manticore->Sphynx | Troll->Colossus, Rock, Phoenix, Mermaid->Siren, Serpent->Sea Dragon |
| **Sorcerer** | Law | Dragon(ice)->Ice Dragon, Soldier->Crusader, Unicorn->Tricorn | Troll->Colossus, Rock, Phoenix, Mermaid->Siren, Serpent->Sea Dragon, Pegasus->Mono Pegasus |
| **Wizard** | Chaos | Dragon->Air Dragon, Barbarian->Mad Fighter, Griffon->Hippogriffon | Wraith->Black Wraith, Cyclops->Ice Giant, Kraken->Tentaclus, Pegasus->Mono Pegasus |
| **Necromancer** | Chaos | Dragon->Death Dragon, Minotaur->Sky Gorgon | Wraith->Black Wraith, Cyclops->Ice Giant, Kraken->Tentaclus, Pegasus->Mono Pegasus, Lizard Man->Hydra |
| **Summoner** | Neutral | Dragon->Silver Dragon+Gold Dragon, Gorem->Iron Gorem | Lizard Man->Hydra |

Arrow notation (A->C) means evolution chain: base monster evolves through levels.

## 7. Force System

### Overview
Forces are **temporary elemental summons** used for direct combat. Each master can summon a force **once per turn** via the FORCE command.

### Rules
- Move cursor onto enemy monster, select FORCE
- Cannot summon without MP
- All forces have **100 HP**
- After battle, forces **do not recover HP**. When HP reaches 0, the force disappears for the rest of the game.
- **Campaign exception**: Forces recover HP between maps, so a lost force can be re-summoned in the next stage.
- Forces do **not gain levels** or experience

### Force-Master Assignments

| Force | HP | Masters | Weapon |
|-------|-----|---------|--------|
| **Fire** | 100 | Warlock or Summoner | Fire Ball |
| **Water** | 100 | Necromancer or Summoner | Fire Ball |
| **Air** | 100 | Sorcerer or Summoner | C Press |
| **Earth** | 100 | Wizard or Summoner | Hellfire |

> **Note on manual discrepancy**: The master description text says Warlock's guardian is Fire, Sorcerer's is Air, Wizard's is Earth, Necromancer's is Water. However, the Force table in the manual assigns Water to Wizard and Earth to Necromancer. The text descriptions appear to match the thematic intent (Wizard=Earth, Necromancer=Water) but the gameplay table may reflect the actual mechanics. This should be verified against the original game.

## 8. Call System (Campaign Mode Only)

The **Recall Table** is available from the second map onward in campaign mode.
- Summon and relocate monsters from previous stages
- Recover HP of previously summoned monsters
- Not available in map mode
- Accessed via the Command Window

## 9. Help System

The **Help** command provides AI-assisted movement suggestions:
- Computer moves the cursor to a recommended position for each of your monsters
- Press C to accept the suggestion
- Or manually move the cursor to override
- Useful for learning strategy or speeding up turns

## 10. Victory and Defeat Conditions

### Game Over Conditions (from manual)

The game ends when:

1. **One kingdom conquers all**: One kingdom occupies all other kingdoms
2. **Player master defeated**: A player-controlled master is defeated by a computer-controlled master. Even if other computer masters still survive in multiple kingdoms, the game is over.
3. **Time expires**: The turn limit is reached. Result is a **tie**.

### Master Defeat Consequences
- When a master is defeated, all towers they controlled become **neutral**
- All monsters summoned by that master **die**

## 11. Resource Management

### Magic Points (MP)
- **Starting value**: Configurable per player at game setup (0-100)
- **Consumed by**: Summoning monsters, casting spells, summoning forces
- **Power scaling**: Higher MP allocation gives strategic advantage (difficulty balancing tool)

### Unit Limits
- Maximum monsters = number of controlled towers + 1
- Capturing more towers allows summoning more units
- Losing towers may put you over the limit (existing units survive but no new summons)

### Experience System
- Monsters gain experience through combat
- Reaching certain experience thresholds causes **level ups**
- Level-up thresholds vary per monster type
- Higher levels increase HP and combat effectiveness
- In campaign mode, surviving monsters carry over experience to next map

## 12. Building Mechanics

### Castle
- One per kingdom, starting position of each master
- Highest defense capabilities against all attacks
- Masters can only move among castles, fortresses, and their towers

### Fortress
- Built adjacent to castles
- Defense as high as castle
- Masters can occupy

### Tower
- Capturable by moving a monster onto it and selecting "OK"
- Changes color to occupying kingdom (neutral = light blue)
- Provides +1 unit limit
- Monsters stationed in tower recover HP at start of each turn
- Key strategic resource - controls summoning capacity and map control

### Occupation
When you move a monster to a tower that is neutral or enemy-controlled:
- Select "OK" to confirm
- Tower changes to your kingdom's color
- "OCCUPATION" message appears
- Tower now counts toward your unit limit and can be used for summoning

## 13. Campaign System

### Structure
- 8 maps played sequentially
- Mission: conquer all other masters on each map

### Progression Between Maps
- **Monster retention**: Surviving monsters transfer to next map
- **Recall Table**: Available from map 2 onward to re-summon and recover previous monsters
- **Force HP recovery**: Forces recover HP between maps (a force lost in one map can return in the next)
- **Experience carries over**: Leveled-up monsters retain their levels

## 14. Game Configuration

At game start:
1. Select a map (in map mode)
2. Select home kingdom (Master). Set each kingdom as "Player" or "Computer"
3. Kingdom order: Blue, Red, Green, Yellow
4. Choose from 5 masters (each has different characteristics)
5. Adjust Magic Power per player (0-100) for difficulty balancing
6. In map mode, BGM can be changed per kingdom
