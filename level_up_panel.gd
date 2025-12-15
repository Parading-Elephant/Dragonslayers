extends Panel
signal closed

func build(old_stats : OldStatData, new_stats : HeroData, skills_learned : Array[SkillData]):
	%LvLine/Old.text = str(old_stats.level)
	%LvLine/New.text = str(new_stats.level)
	
	%HPLine/Old.text = str(old_stats.max_hp)
	%HPLine/New.text = str(new_stats.max_hp)
	
	%MPLine/Old.text = str(old_stats.max_mp)
	%MPLine/New.text = str(new_stats.max_mp)
	
	%PATKLine/Old.text = str(old_stats.patk)
	%PATKLine/New.text = str(new_stats.patk)
	
	%PDEFLine/Old.text = str(old_stats.pdef)
	%PDEFLine/New.text = str(new_stats.pdef)
	
	%MATKLine/Old.text = str(old_stats.matk)
	%MATKLine/New.text = str(new_stats.matk)
	
	%MDEFLine/Old.text = str(old_stats.mdef)
	%MDEFLine/New.text = str(new_stats.mdef)
	
	%SPDLine/Old.text = str(old_stats.spd)
	%SPDLine/New.text = str(new_stats.spd)
	
	if !skills_learned.is_empty():
		print("Learned at least one skill; showing skill section")
		%StatSkillSeparator.show()
		for skill in skills_learned:
			var skill_label = %SkillLabelTemplate.duplicate()
			skill_label.text = "Learned %s!" % skill.c_name
			%LearnedSkills.add_child(skill_label)
			skill_label.show()

func close():
	for i in %LearnedSkills.get_child_count() - 1:
		%LearnedSkills.remove_child(%LearnedSkills.get_child(1))
	hide()
	closed.emit()

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
