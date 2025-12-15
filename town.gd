extends Control
signal valid_selection
signal invalid_selection
signal menu_shift

@export var facilities : Array[FacilityData]
@export var base_shop = preload("res://shop.tscn")
@export var base_tavern = preload("res://tavern.tscn")
@export var base_workshop = preload("res://workshop.tscn")

signal gold_panel_obstructed(b : bool)

# Called when the node enters the scene tree for the first time.
func _ready():
	valid_selection.connect(Sfx._on_valid_input)
	invalid_selection.connect(Sfx._on_invalid_input)
	menu_shift.connect(Sfx._on_menu_shift)
	%Background.texture = AlParty.town_to_load.background
	Bgm.change_theme("town")
	Transition.fade_into_scene()
	initialize()
	
	for facility in facilities:
		var icon : Texture2D
		
		if facility is ShopData:
			icon = preload("res://img/icons/facility_icons/shop_icon.png")
		elif facility is TavernData:
			icon = preload("res://img/icons/facility_icons/tavern_icon.png")
		elif facility is TownExitData:
			icon = preload("res://img/icons/facility_icons/exit_icon.png")
		elif facility is WorkshopData:
			icon = preload("res://img/icons/facility_icons/workshop_icon.png")
		else:
			icon = null
		
		%MainMenu.add_item(facility.c_name, icon)
	
	%MainMenu.grab_focus()
	%MainMenu.select(0)
	
	_update_gold_display()


func initialize():
	var d := AlParty.town_to_load
	
	if d:
		facilities = d.facilities

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func _open_facility_list():
	%MainMenu.show()
	%MainMenu.grab_focus()
	%MainMenu.select(0)

func _close_facility_list():
	%MainMenu.hide()

func _on_main_menu_item_activated(index):
	valid_selection.emit()
	var selected_facility := facilities[index]
	
	# TODO: code to cancel if facility invalid
	
	# close facility list
	_close_facility_list()
	
	if selected_facility is TownExitData:
		AlParty.open_map_screen()
	elif selected_facility is ShopData:
		var new_shop = base_shop.instantiate()
		new_shop.initialize(facilities[index])
		new_shop.shop_left.connect(_on_facility_left)
		new_shop.gold_changed.connect(_update_gold_display)
		
		add_child(new_shop)
		new_shop.gold_panel_obstructed.connect(_on_gold_panel_obstructed)
	elif selected_facility is TavernData:
		var new_tavern = base_tavern.instantiate()
		new_tavern.initialize(facilities[index])
		new_tavern.facility_left.connect(_on_facility_left)
		new_tavern.gold_changed.connect(_update_gold_display)
		new_tavern.gold_panel_obstructed.connect(_on_gold_panel_obstructed)
		
		add_child(new_tavern)
		
	elif selected_facility is WorkshopData:
		var new_workshop = base_workshop.instantiate()
		new_workshop.initialize(selected_facility)
		new_workshop.closed.connect(_on_facility_left)
		
		add_child(new_workshop)
		
func _on_facility_left():
	_open_facility_list()

func _update_gold_display():
	%GoldDisplay/Amount.text = "%s" % AlParty.party_data.gold
	%GoldDisplay/FameAmount.text = "%s" % AlParty.fame


func _on_main_menu_gui_input(_event):
	if Input.is_action_just_pressed("ui_cancel"):
		%MainMenu.focus_mode = FOCUS_NONE
		AlParty.open_map_screen()
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()

func _on_gold_panel_obstructed(b : bool):
	if b:
		%GoldDisplay.hide()
	else:
		%GoldDisplay.show()
