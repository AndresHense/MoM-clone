class_name Monster
extends RefCounted

## Live in-game monster instance with HP, level, position, and status effects.
## Created from static MonsterData definitions.


# Properties from MonsterData (static definition)
var monster_name: String = ""
var base_hp: int = 0
var mobility: int = 0
var movement_type: TerrainData.MovementType
var weapon: Enums.WeaponType
var alignment: Enums.Alignment
var evolves_to: String = ""

# Instance properties (dynamic state)
var hp: int = 0
var max_hp: int = 0
var level: int = 1
var experience: int = 0
var position: Vector2i = Vector2i.ZERO
var owner_index: int = 0  # Kingdom 0-3 (Blue, Red, Green, Yellow)
var has_acted: bool = false
var status_effects: Array[Enums.StatusEffect] = []


## Initialize monster from static MonsterData
func init_from_data(data: Dictionary, start_position: Vector2i, kingdom: int) -> void:
	# Copy static data
	monster_name = data["name"]
	base_hp = data["base_hp"]
	mobility = data["mobility"]
	movement_type = data["movement_type"]
	weapon = data["weapon"]
	alignment = data["alignment"]
	evolves_to = data["evolves_to"]

	# Initialize instance state
	max_hp = base_hp
	hp = max_hp
	position = start_position
	owner_index = kingdom
	level = 1
	experience = 0
	has_acted = false
	status_effects = []


## Reduce HP by damage amount. Cannot go below 0.
func take_damage(amount: int) -> void:
	hp -= amount
	if hp < 0:
		hp = 0


## Increase HP by heal amount. Cannot exceed max_hp.
func heal(amount: int) -> void:
	hp += amount
	if hp > max_hp:
		hp = max_hp


## Returns true if monster is alive (HP > 0)
func is_alive() -> bool:
	return hp > 0


## Add a status effect to the monster
func add_status_effect(effect: Enums.StatusEffect) -> void:
	if not has_status_effect(effect):
		status_effects.append(effect)


## Remove a status effect from the monster
func remove_status_effect(effect: Enums.StatusEffect) -> void:
	var index := status_effects.find(effect)
	if index >= 0:
		status_effects.remove_at(index)


## Check if monster has a specific status effect
func has_status_effect(effect: Enums.StatusEffect) -> bool:
	return status_effects.has(effect)


## Clear all status effects
func clear_status_effects() -> void:
	status_effects.clear()


## Gain experience points
func gain_experience(amount: int) -> void:
	experience += amount


## Level up the monster
## Increases level, max_hp, and restores HP to full
func level_up() -> void:
	level += 1

	# Increase max HP by ~10% of base HP per level
	var hp_increase: int = max(1, base_hp / 10)
	max_hp += hp_increase

	# Restore HP to new max
	hp = max_hp
