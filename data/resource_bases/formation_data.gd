extends Resource
class_name FormationData
enum BattleTypes { LAIR, EVENT }

@export var enemies : Array[EnemyData]
@export var can_flee: bool
@export var enemy_sprite_positions : Array[Vector2] = [Vector2(410, 288)]
@export var summon_blacklisted : Array[bool]
@export var type := BattleTypes.LAIR
@export var post_battle_event : EventData
@export var music_override : String

func _init(_can_flee : bool = true, _enemies : Array[EnemyData] = []):
	can_flee = _can_flee
	enemies = _enemies

func has_blacklist() -> bool:
	return !summon_blacklisted.is_empty()
