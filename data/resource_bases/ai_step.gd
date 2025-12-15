extends Resource
class_name AIStep

@export var options : Array[AISubstep]
@export var skills : Array[SkillData]
@export var weights : Array[int]

func select() -> SkillData:
	var max := 0.0
	var targets : Array[float] = []
	var selection : int
	var roll : float
	
	for i in options.size():
		var option = options[i]
		
		max += option.weight
		targets.append(max)
	
	roll = randf_range(0, max)
	
	for i in targets.size():
		var target = targets[i]
		
		if roll < target:
			return options[selection].skill
	
	printerr("No skill selected")
	return null
