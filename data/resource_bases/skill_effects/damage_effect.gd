extends EffectData
class_name DamageEffect
enum Types { STAT, PERCENTILE, FLAT, LEAVE_INTEGER_REMAINING }

@export_category("Damage")
## Which damage formula to use. STAT: based on stat weights and user/target states. PERCENTILE: based on target's current HP. FLAT: fixed
@export var damage_formula : Types = Types.STAT
@export var user_patk_weight : float
@export var user_matk_weight: float
@export var target_pdef_weight : float
@export var target_mdef_weight : float
## Flat damage (if damage_formula = FLAT) or HP to leasve (if damage_formula = LEAVE_INTEGER_REMAINING)
@export var flat_damage : int
## Percentage of target's maximum HP dealt as damage (if damage_formula = PERCENTILE) OR amount of HP to leave left (if damage_formula = LEAVE_INTEGER_REMAINING)
@export var percentile_damage : float

@export_category("Accuracy")
## If TRUE, skill rolls accuracy check when used
@export var can_miss : bool
## Base chance in 100 for skill to hit
@export var base_accuracy : int

@export_category("Type")
## Skill element; damage is multiplied by target's elemental affinity
@export var element : ElementMultiplierSet.Elements
## Skill damage type (physical/magical); determines which buffs and debuffs affect skill
@export var damage_type : DamageTypes
## Skill deals double damage to specified phylum. Default 0 = None. Should probably add var phylum_multiplier : int and code to make phylum_multiplier do nothing if 0
@export var eff_phylum : Combatant.Phylums

@export_category("Flags")
## If TRUE, effect can't do more damage than target has HP; used for HP-leeching effects
@export var damage_capped_to_hp : bool = false
## If TRUE, effect deals double damage to targets who can't act
@export var double_damage_vs_inactionable : bool = false
## If TRUE, effect deals double damage to targets who haven't acted this turn
@export var double_damage_vs_hasnt_acted : bool = false
## If >0, damage increases as user's HP decreases. I don't remember the formula
@export var lost_hp_mult : float = 0.0
