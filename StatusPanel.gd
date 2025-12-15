extends Panel

@onready var equipment = %Equipment
@onready var skill_list = %SkillList
@onready var column_0 = $MarginContainer/VBoxContainer/SkillList/Column0
var skill_template = preload("res://skill_template.tscn")


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func initialize(h : HeroData):
	%Name.text = h.c_name
	%LevelValue.text = "%s" % h.level
	%CurrentEXP.text = "%s" % h.xp
	%EXPToNext.text = "%s" % h.exp_requirements[h.level + 1]
	
	%HP.text = "HP: %s" % h.max_hp
	%MP.text = "MP: %s" % h.max_mp
	%PATK.text = "P.ATK: %s" % h.patk
	%PDEF.text = "P.DEF: %s" % h.pdef
	%MATK.text = "M.ATK: %s" % h.matk
	%MDEF.text = "M.DEF: %s" % h.mdef
	%SPD.text = "SPD: %s" % h.spd
	%EVA.text = "EVA: %s" % h.eva
	
	for n in 4:
		equipment.get_child(n).get_child(0).texture = h.equipped_items[n].icon
		equipment.get_child(n).get_child(1).text = h.equipped_items[n].c_name
	
	for i in %ProficiencyIconContainer.get_child_count():
		%ProficiencyIconContainer.remove_child(%ProficiencyIconContainer.get_child(0))
	
	var prof_icons := Utilities.proficiencies_to_icon_array(h)
	
	for icon in prof_icons:
		%ProficiencyIconContainer.add_child(icon)
	
#	var sl := ""
#	var first_skill := true
#
#	for skill in h.skills:
#		if(!first_skill):
#			sl += ", "
#		else:
#			first_skill = false
#		sl += "%s" % skill.c_name
		
#	%SkillListOld.text = sl
	
	for child in column_0.get_children():
		column_0.remove_child(child)
	for skill in h.skills:
		var skill_hbox = skill_template.instantiate()
		skill_hbox.get_child(0).texture = skill.icon
		skill_hbox.get_child(1).text = skill.c_name
		column_0.add_child(skill_hbox)
		skill_hbox.show()
		pass
	if h.has_monster_abilities:
		for m in h.monster_abilities:
			var skill = m.get_skill()
			var skill_hbox = skill_template.instantiate()
			skill_hbox.get_child(0).texture = skill.icon
			skill_hbox.get_child(1).text = skill.c_name
			column_0.add_child(skill_hbox)
			skill_hbox.show()
