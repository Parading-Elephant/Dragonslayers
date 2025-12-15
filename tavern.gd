extends Control
signal facility_left
signal invalid_selection
signal valid_selection
signal menu_shift
signal gold_changed
signal gold_panel_obstructed(b : bool)

@export var d : TavernData
var current_rumor_menu : RumorData.Types
var party_member_index : int

var equipment_menu_packed = preload("res://equip_menu.tscn")

#var LastMenu : ItemList

# Called when the node enters the scene tree for the first time.
func _ready():
	menu_shift.connect(Sfx._on_menu_shift)
	valid_selection.connect(Sfx._on_valid_input)
	invalid_selection.connect(Sfx._on_invalid_input)
	%MainOptionList.select(0)
	%MainOptionList.grab_focus()
	
	# mark patrons as met
	for patron in d.patrons:
		if AlParty.fame >= patron.min_fame:
			AlParty.patron_met[patron.id] = true

func initialize(data : TavernData):
	d = data

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_submenu_closed():
	pass
	# open previous menu
	#LastMenu.build()
	#LastMenu.show()
	#LastMenu.grab_focus()

func open_menu(menu : ItemList, reset_selection : bool):
	menu.show()
	
	if(reset_selection):
		menu.select(0)
	menu.grab_focus()

func close_menu(menu : ItemList):
	menu.hide()

func build_party_menu():
	%PartyMemberList.clear()
	for h in AlParty.party_data.heroes:
		%PartyMemberList.add_item(h.c_name)

func build_rumor_menu(t : RumorData.Types):
	var rumor_list : Array[RumorData]
	var rumor_menu = %RumorList
	
	current_rumor_menu = t
	
	rumor_menu.clear()
	
	if t == RumorData.Types.LAIR:
		rumor_list = d.lair_rumors
	elif t == RumorData.Types.MONSTER:
		rumor_list = d.monster_rumors
	elif t == RumorData.Types.TREASURE:
		rumor_list = d.treasure_rumors
	
	for index in rumor_list.size():
		var r = rumor_list[index]
		
		#var is_selectable = r.purchased || (AlParty.party_data.gold >= r.cost)
		
		rumor_menu.add_item(rumor_list[index].c_name)
		#rumor_menu.set_item_disabled(index, !is_selectable)
		
		var price_string : String
		var is_unaffordable : bool = (!r.purchased && (r.cost > AlParty.party_data.gold))
		
		if r.purchased:
			price_string = "Bought"
		else:
			price_string = "%s" % r.cost
		
		%RumorPrices.get_child(index).text = price_string
		
		if(is_unaffordable):
			%RumorPrices.get_child(index).self_modulate = Color.INDIAN_RED
		else:
			%RumorPrices.get_child(index).self_modulate = Color.WHITE
			
		%RumorPrices.get_child(index).show()
	
	_update_rumor_text_display(rumor_list[0])

func update_rumor_menu():
	var rumor_list : Array[RumorData]
	
	if current_rumor_menu == RumorData.Types.LAIR:
		rumor_list = d.lair_rumors
	elif current_rumor_menu == RumorData.Types.MONSTER:
		rumor_list = d.monster_rumors
	elif current_rumor_menu == RumorData.Types.TREASURE:
		rumor_list = d.treasure_rumors
	
	_update_rumor_text_display(rumor_list[0])
	
	for index in rumor_list.size():
		var r = rumor_list[index]
		
		#var is_selectable = r.purchased || (AlParty.party_data.gold >= r.cost)
		
		#%RumorList.set_item_disabled(index, !is_selectable)
		
		var price_string : String
		var is_unaffordable : bool = (!r.purchased && (r.cost > AlParty.party_data.gold))
		
		if r.purchased:
			price_string = "Bought"
		else:
			price_string = "%s" % r.cost
		
		%RumorPrices.get_child(index).text = price_string
		
		if(is_unaffordable):
			%RumorPrices.get_child(index).self_modulate = Color.INDIAN_RED
		else:
			%RumorPrices.get_child(index).self_modulate = Color.WHITE
		
		%RumorPrices.get_child(index).show()

func _on_main_option_list_item_activated(index):
	
	if(index == 0):
		valid_selection.emit()
		close_menu(%MainOptionList)
		open_menu(%BartenderOptionList, true)
	elif(index == 1):
		build_patron_list()
		if %PatronList.item_count != 0:
			valid_selection.emit()
			close_menu(%MainOptionList)
			open_menu(%PatronList, true)
		else:
			# TODO: display empty list
			print("No patrons to display")
			invalid_selection.emit()
	elif(index == 2):
		valid_selection.emit()
		# hide gold panel (will be onstructed)
		gold_panel_obstructed.emit(true)
		close_menu(%MainOptionList)
		build_party_menu()
		open_menu(%PartyMemberList, true)
		%StatusPanel.initialize(AlParty.party_data.heroes[0])
		%StatusPanel.show()
	elif(index == 3):
		valid_selection.emit()
		facility_left.emit()
		queue_free()

func _on_bartender_option_list_item_activated(index):
	var rumor_list : Array[RumorData]
	
	if current_rumor_menu == RumorData.Types.LAIR:
		rumor_list = d.lair_rumors
#	elif current_rumor_menu == RumorData.Types.MONSTER:
#		rumor_list = d.monster_rumors
#	elif current_rumor_menu == RumorData.Types.TREASURE:
#		rumor_list = d.treasure_rumors
	
	valid_selection.emit()
	close_menu(%BartenderOptionList)
	build_rumor_menu(index)
	open_menu(%RumorList, true)
	%RumorTextDisplay.show()

func _on_rumor_list_item_activated(index):
	var rumor_list : Array[RumorData]
	
	if current_rumor_menu == RumorData.Types.LAIR:
		rumor_list = d.lair_rumors
	elif current_rumor_menu == RumorData.Types.MONSTER:
		rumor_list = d.monster_rumors
	elif current_rumor_menu == RumorData.Types.TREASURE:
		rumor_list = d.treasure_rumors
	
	var r = rumor_list[index]
	
	if((r.purchased == true) || r.cost > AlParty.party_data.gold):
		invalid_selection.emit()
		return
	
	valid_selection.emit()
	
	AlParty.party_data.gold -= r.cost
	gold_changed.emit()
	r.purchased = true
	
	update_rumor_menu()
	_update_rumor_text_display(r)

# feed rumor text to RumorTextDisplay panel
func _on_rumor_list_item_selected(index):
	var rumor_list : Array[RumorData]
	
	if current_rumor_menu == RumorData.Types.LAIR:
		rumor_list = d.lair_rumors
	elif current_rumor_menu == RumorData.Types.MONSTER:
		rumor_list = d.monster_rumors
	elif current_rumor_menu == RumorData.Types.TREASURE:
		rumor_list = d.treasure_rumors
	
	var r = rumor_list[index]
	
	_update_rumor_text_display(r)

func _update_rumor_text_display(r : RumorData):
	%RumorTeaser.text = r.teaser
	if(r.purchased):
		%RumorInfo.text = r.info
	else:
		%RumorInfo.text = "???"

func _on_bartender_option_list_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		close_menu(%BartenderOptionList)
		close_menu(%PartyMemberList)
		close_menu(%PatronList)
		%StatusPanel.hide()
		open_menu(%MainOptionList, false)
		
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()

func _on_rumor_list_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		close_menu(%RumorList)
		%RumorTextDisplay.hide()
		open_menu(%BartenderOptionList, false)
	
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()

func _on_patron_list_item_activated(index):
	valid_selection.emit()
	gold_panel_obstructed.emit(true)
	
	%PatronScreen.patron = AlParty.patron_dictionary[%PatronList.get_id(index)]
	build_patron_screen()
	
	close_menu(%PatronList)
	%PatronScreen.show_and_grab()

func build_patron_list():
	%PatronList.clear_patrons()
	for patron_id in AlParty.patron_locations.keys():
		if AlParty.patron_locations[patron_id] == d.id:
			print("Adding %s" % patron_id)
			%PatronList.add_patron(patron_id)

func build_patron_screen():
	# hide gold panel (obstructed by screen)
	gold_panel_obstructed.emit(true)
	%PatronScreen.build()

func _on_patron_screen_accepted():
	# show gold panel (no longer obstructed by screen)
	gold_panel_obstructed.emit(false)
	AlParty.add_to_party(%PatronScreen.patron.id)
	
	build_patron_list()
	if %PatronList.item_count != 0:
		open_menu(%PatronList, true)
	else:
		open_menu(%MainOptionList, true)

func _on_patron_screen_rejected():
	# show gold panel (no longer obstructed by screen)
	gold_panel_obstructed.emit(false)
	open_menu(%PatronList, false)

func _on_party_member_list_item_activated(index):
	valid_selection.emit()
	print("Setting PMI to %s" % index)
	party_member_index = index
	
	%PartyMemberList.hide()
	#%StatusPanel.hide()
	open_menu(%PartyMemberOptions, true)

func _on_party_member_list_item_selected(index):
	%StatusPanel.initialize(AlParty.party_data.heroes[index])

func _on_party_member_options_item_activated(index):
	%StatusPanel.hide()
	if(index == 0):
		valid_selection.emit()
		var equi = equipment_menu_packed.instantiate()
		equi.closed.connect(_on_equipment_menu_closed)
		equi.initialize(party_member_index)
		
		close_menu(%PartyMemberOptions)
		add_child(equi)
		
	if(index == 1):
		if(party_member_index != 0):
			valid_selection.emit()
			print(party_member_index)
			AlParty.remove_from_party(party_member_index, d.id)
			
			
			close_menu(%PartyMemberOptions)
			
			build_party_menu()
			open_menu(%PartyMemberList, true)
			%StatusPanel.initialize(AlParty.party_data.heroes[0])
			%StatusPanel.show()
		else:
			invalid_selection.emit()
			print("Can't kick out main character")


func _on_party_member_options_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		close_menu(%PartyMemberOptions)
		open_menu(%PartyMemberList, false)
		%StatusPanel.show()
	if(Input.is_action_just_pressed("cheat")):
		AlParty.fame += 10_000
		AlParty.party_data.gold += 10_000
		AlParty.inventory.append(preload("res://data/items/equipment/debug_ring.tres"))
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()

func _on_equipment_menu_closed():
	%StatusPanel.show()
	open_menu(%PartyMemberOptions, false)


func _on_main_option_list_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		facility_left.emit()
		queue_free()
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()

func _on_main_option_list_focus_entered():
	gold_panel_obstructed.emit(false)
