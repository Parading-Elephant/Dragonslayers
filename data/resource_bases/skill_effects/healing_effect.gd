extends EffectData
class_name HealingEffect

enum HealingFormulaTypes { FLAT, STAT, PERCENTILE, DRAIN }

## Determines healing amount formula. FLAT: fixed number; used for items. STAT: based on user and target stats multiplied by given stat weights. PERCENTILE: based on target's max HP. DRAIN: based on damage dealt by last attack; remember to precede this effect with an attack and set skips_effect_on_miss
@export var formula_type : HealingFormulaTypes
## If TRUE, skill can revive dead allies. Remember to set can_target_dead on skill!
@export var revives_dead := false
## Healing amount (if formula_type = FLAT)
@export var flat_healing : int
## Percentage of target's max HP restored (if formula_type = PERCENTILE)
@export var percentile_healing : float

@export var patk_weight : float
@export var matk_weight : float
## Percentage of USER's current HP restored (if formula_type = STAT)? I think?
@export var current_hp_weight : float
