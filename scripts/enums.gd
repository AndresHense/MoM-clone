class_name Enums

## Global enumerations for game entities, alignments, weapons, and status effects.
## Used by monsters, masters, forces, buildings, and spell system.


enum Alignment {
	LAW,
	CHAOS,
	NEUTRAL,
}


enum WeaponType {
	NONE,
	LIGHTNING,
	H_THUNDER,
	M_BLAST,
	M_ARROW,
	M_STORM,
	FIRE_BALL,
	F_PRESS,
	C_BALL,
	C_PRESS,
	SPEAR,
	SWORD,
	SWORD_F,
	HELLFIRE,
	FIST,
	DEATH_CRY,
	ICE_SWORD,
}


enum ForceType {
	FIRE,
	WATER,
	AIR,
	EARTH,
}


enum MasterType {
	WARLOCK,
	SORCERER,
	WIZARD,
	NECROMANCER,
	SUMMONER,
}


enum BuildingType {
	CASTLE,
	FORTRESS,
	TOWER,
}


enum StatusEffect {
	SLEEP,
	STONE,
	CONFUSED,
	QUICK,
	SHIELDED,
	FAST,
}
