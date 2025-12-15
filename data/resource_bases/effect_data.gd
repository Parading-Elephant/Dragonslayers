extends Resource
class_name EffectData

enum DamageTypes {NONE = 0, PHYSICAL = 1, MAGICAL = 2}
enum EffectTargetingTypes {ENEMY_SELECTED = 0, ENEMY_ALL = 1, ENEMY_RANDOM = 2, ALLY_SELECTED = 3, ALLY_ALL = 4, ALLY_RANDOM = 5, SELF = 6, HIT_BY_PREVIOUS = 7}

@export_category("Meta")
## Doesn't do anything
@export var c_name : String
## Doesn't do anything
@export var notes : String
## Whether skill has animation. Buggy if false. Remember to set animation
@export var has_animation : bool = true
## Animation file to call
@export var animation : String

@export_category("Initialization")
## Determines who gets targeted by effect. Remember to set skill's targeting_type too
@export var targeting_type : EffectTargetingTypes
## If TRUE, effect can target dead combatants
@export var can_target_dead : bool = false
## Prevents effect from affecting combatants with specified IDs
@export var cant_target_id : Array[String]
## Prevents effect from affecting combatants without specified state IDs
@export var required_target_state : String = ""

func _init():
	targeting_type = EffectTargetingTypes.ENEMY_SELECTED
