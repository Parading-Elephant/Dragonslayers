extends Resource
class_name SkillData

enum CostTypes {MP = 0, HP = 1, FREE = 2}
enum DamageTypes {NONE = 0, PHYSICAL = 1, MAGICAL = 2}
enum TargetingTypes {ENEMY_ONE = 0, ENEMY_ALL = 1, ENEMY_RANDOM = 2, ALLY_ONE = 3, ALLY_ALL = 4, ALLY_RANDOM = 5, SELF = 6, DEAD_ALLY = 7}

@export_group("Identifiers")
## Display name
@export var c_name : String
# might add short name?
## Internal ID
@export var id : String
## Skill description
@export_multiline var description : String
## TRUE if skill is basic attack or replacement, FALSE otherwise
@export var is_basic_attack := false
## Skill menu icon
@export var icon : Texture2D = preload("res://img/icons/items/empty.png")
#@export var override_user_name := ""
#@export var override_skill_window := ""
## If TRUE, skill overrides paralysis, stun, etc.
@export var ignores_cant_act := false

@export_group("Cost")
## Resource consumed by skill
@export var cost_type : CostTypes
## Magnitude consumed
@export var cost_value : int
## State required to use and trigger skill
@export var required_state : String = ""

@export_group("Speed")
## Multiplies user's SPD when determining turn order
@export var speed_multiplier := 1.0
## Absolute priority value; takes precedent over SPD
@export var priority := 0

@export_group("Effects")
## Determines which targeting menu is used when skill is selected. Remember to set each effect's targeting_type too!
@export var targeting_type : TargetingTypes
## List of skill effects to trigger in order
@export var effects : Array[EffectData]
#@export var require_previous_effect_hit : Array[bool] # if true, only triggers if the previous effect hit
@export var can_target_dead : bool
## If TRUE, defined effects will be skipped if the previous effect missed
@export var skips_effects_on_miss : bool = false
## Effects to skip on miss
@export var skip_effect_n_on_miss : Array[bool] = [false, true, true, true, true, true, true, true]
@export var selects_random_effect : bool = false # TODO: implement this

## Skill element. This currently has no mechanical impact (defined per-effect)
@export var element : ElementMultiplierSet.Elements
## Skill damage type. This currently has no mechanical impact (defined per-effect)
@export var damage_type : DamageTypes

@export var notes : String
@export var music_override : String = ""

func _init(_c_name : String = " ", _id : String = " ", _cost_type : CostTypes = CostTypes.FREE, _cost_value : int = 0, _speed_multiplier : float = 1.0, _priority : int = 0,
		_user_patk_weight : float = 0.0, _user_matk_weight : float = 0.0, _target_pdef_weight : float = 0.0, _target_mdef_weight : float = 0.0,
		_base_accuracy : int = 98, _element := ElementMultiplierSet.Elements.NONE, _damage_type : DamageTypes = DamageTypes.NONE):
	c_name = _c_name
	id = _id
	
	cost_type = _cost_type
	cost_value = _cost_value
	
	speed_multiplier = _speed_multiplier
	priority = _priority
	
	element = _element
	damage_type = _damage_type

func targets_ally() -> bool:
	
#	for effect in effects:
#		if (effect.targeting_type == 3 || effect.targeting_type == 4 || effect.targeting_type == 5 || effect.targeting_type == 6):
#			return true

	if targeting_type == TargetingTypes.ALLY_ALL || targeting_type == TargetingTypes.ALLY_ONE || targeting_type == TargetingTypes.ALLY_RANDOM || targeting_type == TargetingTypes.DEAD_ALLY || targeting_type == TargetingTypes.SELF:
		return true
	else:
		return false

func targets_enemy() -> bool:
	
#	for effect in effects:
#		if (effect.targeting_type == 0 || effect.targeting_type == 1 || effect.targeting_type == 2):
#			return true 
	
	if targeting_type == TargetingTypes.ENEMY_ALL || targeting_type == TargetingTypes.ENEMY_ONE || targeting_type == TargetingTypes.ENEMY_RANDOM:
		return true
	else: 
		return false
