extends Node

var global_rn : float = 0.0

#func randi_range(from : int, to : int) -> int:
#	return _RNG.randi_range(from, to)
#
#func randf_range(from : float, to : float) -> float:
#	return _RNG.randf_range(from, to)

# Select a random item from the first array. Each array's chance of being picked
# is X/Y, where X is the corresponding weight and Y is the sum of all weights.
func pick_random_weighted(items : Array, weights : Array[float]):
	if items.size() != weights.size():
		printerr("pick_random_weighted(): Array sizes don't match (%s vs. %s)" % [items.size(), weights.size()])
	
	var max := 0.0
	var targets : Array[float] = []
	var selection : int
	var roll : float
	
	for i in weights.size():
		max += weights[i]
		targets.append(max)
	
	roll = randf_range(0, max)
	
	for i in targets.size():
		var target = targets[i]
		
		if roll < target:
			return items[selection]
	
	printerr("No item selected")
	return null

func change_rn() -> void:
	global_rn = randf()
