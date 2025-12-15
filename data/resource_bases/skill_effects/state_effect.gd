extends EffectData
class_name StateEffect

enum StateEffectTypes { BUFF, DEBUFF, AILMENT, OTHER }
enum MagnitudeFormulas { NONE, FLAT, STAT}

@export var type : StateEffectTypes
## Can the effect miss? Typically TRUE for ailments and FALSE for everything else. Watch out: if FALSE, not even status immunity applies
@export var can_miss := false			# 
## Does the effect wear off after a certain number of turns? almost always TRUE
@export var is_indefinite := false		
## Base turn count; overrides value provided in state resource
@export var base_turns : int

## State to inflict
@export var state : StateData
#@export var self_stacking := false		# NYI
## Base chance to hit in 100 (if can_miss = true); multiplied by target's ailment resistance
@export var base_accuracy : int = 100

## Ailment resistance to check
@export var ailment_resistance_type := AilmentMultiplierSet.Ailments.NONE

## Magnitude formula (for poison etc.). FLAT = fixed; STAT = based on provided weights
@export var magnitude_formula := MagnitudeFormulas.NONE
## Flat magnitude
@export var flat_magnitude : int
@export var matk_weight : float
