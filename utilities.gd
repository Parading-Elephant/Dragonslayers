extends Node

var weapon_prof_icons : Array[Texture2D] = [preload("res://img/icons/items/empty.png"),
preload("res://img/icons/items/knife.png"),
preload("res://img/icons/items/sword.png"),
preload("res://img/icons/items/club.png"),
preload("res://img/icons/items/bow.png"),
preload("res://img/icons/items/lance.png"),
preload("res://img/icons/items/staff.png"),
preload("res://img/icons/items/axe.png")]

var armor_prof_icons : Array[Texture2D] = [preload("res://img/icons/items/empty.png"),
preload("res://img/icons/items/torso_l.png"),
preload("res://img/icons/items/torso_m.png"),
preload("res://img/icons/items/torso_h.png")]

var prof_icon_template := preload("res://proficiency_icon_template.tscn")

#func pick_random_weighted(items : Array, weights : Array[float]):
#	if items.size() != weights.size():
#		printerr("pick_random_weighted(): Array sizes don't match")
#		return null
#
#	var targets : Array[float] = []
#	var max := 0.0
#	var roll : float
#
#	# build target array
#	for i in weights.size():
#		var weight = weights[i]
#
#		if weight <= 0.0:
#			printerr("pick_random_weighted: item %s has negative weight" % i)
#		else:
#			max += weight
#			targets.append(max)
#
#	# get random item
#	roll = randf_range(0, max)
#	for i in targets.size():
#		if roll <= targets[i]:
#			return items[i]
#
#	printerr("pick_random_weighted: function concluded without picking an item")

func proficiencies_to_icon_array(h : HeroData) -> Array[TextureRect]:
	var prof_icons : Array[TextureRect] = []
	
	for i in h.weapon_proficiencies.size():
		if h.weapon_proficiencies[i]:
			var new_icon = prof_icon_template.instantiate()
			new_icon.texture = weapon_prof_icons[i]
			prof_icons.append(new_icon)
	
	var armor_icon = prof_icon_template.instantiate()
	if h.armor_proficiencies[3]:
		armor_icon.texture = armor_prof_icons[3]
	elif h.armor_proficiencies[2]:
		armor_icon.texture = armor_prof_icons[2]
	elif h.armor_proficiencies[1]:
		armor_icon.texture = armor_prof_icons[1]
	else:
		printerr("No valid armor proficiencies")
		armor_icon.texture = armor_prof_icons[0]
	prof_icons.append(armor_icon)
	
	return prof_icons
	
#	for i in patron.hero_data().weapon_proficiencies.size():
#		if patron.hero_data().weapon_proficiencies[i]:
#			var icon = %ProficiencyIconTemplate.duplicate()
#			icon.texture = weapon_prof_icons[i]
#			%ProficiencyIcons.add_child(icon)
#			icon.show()
#
#	var icon = %ProficiencyIconTemplate.duplicate()
#
#	# add armor icon
#	if patron.hero_data().armor_proficiencies[3]:
#		icon.texture = armor_prof_icons[3]
#	elif patron.hero_data().armor_proficiencies[2]:
#		icon.texture = armor_prof_icons[2]
#	elif patron.hero_data().armor_proficiencies[1]:
#		icon.texture = armor_prof_icons[1]
#	else:
#		printerr("No valid armor proficiencies")
#		icon.texture = armor_prof_icons[0]

func count_members_with_state(arr : Array, state_id : String) -> int:
	var count := 0
	
	for member in arr:
		if member.has_state(state_id):
			count += 1
	
	return count
