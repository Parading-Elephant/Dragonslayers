extends LocationData
class_name LairData

enum Stats { HP, MP, PATK, PDEF, MATK, MDEF, SPD, EVA }

@export var is_cleared : bool
@export var background : Texture2D = preload("res://img/backgrounds/battle.png")
@export var formation : FormationData
@export var entry_event : EventData
@export var victory_event : EventData

# rewards
@export var gold : int
@export var fame : int
@export var xp : int
@export var items : Array[ItemData]
@export var has_skill := true
@export var skill_absorbed : SkillData
@export var absorb_penalty_stat : Stats
@export var absorb_penalty_value : int

@export var locations_unlocked : Array[LocationData]

func generate_ability_resource() -> MonsterAbility:
	return MonsterAbility.new(skill_absorbed.id, int(absorb_penalty_stat), absorb_penalty_value, id)
