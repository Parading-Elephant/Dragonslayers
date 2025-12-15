extends Control
signal accepted
signal rejected
signal invalid_option_selected

var patron : PatronData
var fame_req_met : bool

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func build():
	fame_req_met = AlParty.fame >= patron.min_fame
	
	%Name.text = patron.c_name
	%LevelLabel.text = "Lv. %s" % patron.level()
	%MinFame2.text = "%s" % patron.min_fame
	#%Attribute.text = patron.attribute
	%Share2.text = "%s" % patron.hero_data().share_as_string()
	#%Weapons.text = "Weapons: %s" % patron.weapon_proficiencies()
	#%Armor.text = "Armor: %s" % patron.armor_proficiency()
	%BubbleText.text = patron.prejoin_quote
	%BubbleText.show()
	%PortraitSmall.texture = patron.small_portrait
	
	if(patron.has_attribute):
		pass
		#%Attribute.show()
	else:
		pass
		#%Attribute.hide()
	
	if(fame_req_met):
		%MinFame2.self_modulate = Color.WHITE
	else:
		%MinFame2.self_modulate = Color.RED
	
	for child in %ProficiencyIcons.get_children():
		%ProficiencyIcons.remove_child(child)
	
	# add weapon icons
	var prof_icons = Utilities.proficiencies_to_icon_array(patron.hero_data())
	
	for icon in prof_icons:
		%ProficiencyIcons.add_child(icon)

func show_and_grab():
	show()
	%RecruitChoice.grab_focus()
	%RecruitChoice.select(0)

func _on_recruit_choice_item_activated(index):
	if(index == 0):
		if(fame_req_met && AlParty.party_data.heroes.size() < 4):
			accepted.emit()
			hide()
		else:
			invalid_option_selected.emit()
			if(!fame_req_met):
				Gfx.draw_popup_band("Insufficient fame!")
			elif(AlParty.party_data.heroes.size() >= 4):
				Gfx.draw_popup_band("Party already full!")
	
	elif(index == 1):
		rejected.emit()
		%RecruitChoice.show()
		hide()


func _on_recruit_choice_cancelled():
	%RecruitChoice.show()
	rejected.emit()
	hide()
