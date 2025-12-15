extends Control
signal closed

var hero : HeroData
var full_skill_list : Array[SkillData]

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func _initialize(h : HeroData):
	hero = h
	
	# build full skill list
	full_skill_list = h.skills.duplicate()
	if h.has_monster_abilities:
		for ability in h.monster_abilities:
			full_skill_list.append(ability.get_skill())
	
	for label in %SkillCosts.get_children():
		label.hide()
	
	for i in full_skill_list.size():
		var sk := full_skill_list[i]
		%SkillMenu.add_item(sk.c_name)
		if sk.cost_value == 0:
			%SkillCosts.get_child(i).text = ""
		else:
			%SkillCosts.get_child(i).text = str(sk.cost_value)
		%SkillCosts.get_child(i).show()
	
	%SkillMenu.select(0)
	update_description(full_skill_list[0])

func open(h : HeroData):
	_initialize(h)
	show()
	%SkillMenu.show()
	%SkillMenu.grab_focus()

func close():
	%SkillMenu.clear()
	hide()
	closed.emit()

func update_description(skill : SkillData):
	%SkillDescriptionLabel.text = skill.description

func _on_skill_menu_item_selected(index):
	update_description(full_skill_list[index])

func _on_skill_menu_gui_input(_event):
	if Input.is_action_just_pressed("ui_cancel"):
		close()
