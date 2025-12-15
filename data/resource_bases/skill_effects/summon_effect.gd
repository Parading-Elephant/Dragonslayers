extends EffectData
class_name SummonEffect

## Enemies to summon (by ID)
@export var summons : Array[String]

## Sprite slots to summon them into; if blank, skill will use whatever's available
@export var summon_positions : Array[int]

## If true, summon will only proc if no enemies are on the field
@export var req_empty_field := false

func summon_count() -> int:
	return summons.size()

func has_hardcoded_sprite_slots() -> bool:
	return summon_positions.size() != 0
