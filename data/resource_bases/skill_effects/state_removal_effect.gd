extends EffectData
class_name StateRemovalEffect

## Removes any states with specified ID
@export var removes_specific_id := ""
## Removes ALL buffs
@export var removes_buffs    := false
## Removes ALL debuffs
@export var removes_debuffs  := false
## Removes SPECIFIED ailments
@export var removes_ailments := false
## Ailments to remove (if removes_ailments = true)
@export var ailment_types_to_remove : Array[bool] = [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false]
## If TRUE, can miss
@export var can_miss := false
## Chance in 100 to mit if can_miss = true
@export var accuracy := 100
