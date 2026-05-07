extends Control
signal location_selected(location : Location)
signal invalid_selection
signal valid_selection
signal menu_shift
signal arrived(location : Location)

@onready var Global = get_node("/root/AlParty")
@onready var player = %Player
@onready var debug_menu = $DebugMenu

@export var px_per_second := 300.0
@export var px_per_day := 120.0
@export var event_rate_per_px := 0.003
#@export var event_rate_per_px := 0.002

@export var ENCOUNTER_MIN_PROGRESS := 0.2
@export var ENCOUNTER_MAX_PROGRESS := 0.8

@onready var location_dictionary : Dictionary = {}
@onready var file_menu = $FileMenu

@onready var cave_cleared_tex = preload("res://img/map_icons/cave_cleared.png")
@onready var cave_cleared_highlit_tex = preload("res://img/map_icons/cave_cleared_highlit.png")

var player_tween : Tween
var time_tween : Tween

var last_location : Location
var current_location : Location
var selected_location : Location
#var player_coordinates
var traveling := false
var total_distance := 0
var event_queued := false
var encounter_triggered_at := 0

var initialized := false

# Called when the node enters the scene tree for the first time.
func _ready():
	valid_selection.connect(Sfx._on_valid_input)
	invalid_selection.connect(Sfx._on_invalid_input)
	menu_shift.connect(Sfx._on_menu_shift)
	%TimeLabel.text = str("Year 0, Day %s" % AlParty.day)
	%Player.play()
	Transition.fade_into_scene()
	Bgm.change_theme("map")
	
	if(!initialized):
		#arrived.connect(AlParty.load_location)
		
		build_location_dict()
		
		var locations = _get_locations_as_list(false)

		for location in locations:
			location.focus_entered_c.connect(_on_location_grab_focus)
			location.pressed_c.connect(_on_location_pressed)
			location.gui_input.connect(_on_location_gui_input)
			
			# set textures for lairs based on 
			if location.is_cleared():
				location.texture_normal = cave_cleared_tex
				location.texture_focused = cave_cleared_highlit_tex
				location.set_focus_mode(FOCUS_NONE)
				

		#last_location = locations[Global.last_location]
		
		initialized = true
	else:
		print("Already initialized")
	
	for key in location_dictionary.keys():
		if AlParty.location_known_statuses.has(key) && AlParty.location_known_statuses[key]:
			location_dictionary[key].show()
		else:
			location_dictionary[key].hide()
	
	if AlParty.last_location:
		last_location = location_dictionary[AlParty.last_location]
	else:
		last_location = %OldLivadeia
		
	# if resuming a suspended journey after an event, set position to saved position:
	if AlParty.currently_traveling:
		# load saved data
		player.position = AlParty.player_position
		selected_location = location_dictionary[AlParty.selected_location]
		
		# prevent input shenanigans
		traveling = true
		for location in %Locations.get_children():
			if location != selected_location:
				location.focus_mode = FOCUS_NONE
	
	# otherwise, set position to current location's position
	else:
		%Player.position = last_location.position
		selected_location = last_location
	
	selected_location.grab_focus()
	
	# build file menu
	for i in AlParty.save_dirs.size():
		var save_dir = AlParty.save_dirs[i]
		file_menu.add_item(save_dir)
	file_menu.add_item("Cancel")
	
	await Transition.fade_complete
	
	if AlParty.currently_traveling:
		_move_hero(selected_location, true)
		AlParty.currently_traveling = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if(traveling):
		# update time label
		@warning_ignore("integer_division")
		%TimeLabel.text = str("Year %s, Day %s" % [AlParty.day / 365, AlParty.day % 365])
		
		# check if it's time to trigger an event
		if event_queued && get_distance_from_origin() >= encounter_triggered_at:
			print("Event triggered")
			AlParty.event_flags.next_event = AlParty.event_flags._get_event()
			_trigger_event()
			event_queued = false

func _get_locations_as_list(_known_only : bool) -> Array:
	return %Locations.get_children()

func _on_location_grab_focus(l : Location):
	#%Player.position = l.position
	%CurrentLocationName.text = l.c_name
	selected_location = l
	
func _on_location_pressed(l : Location):
	# if traveling, do nothing
	if traveling:
		return
	
	# if hero isn't at location, move there
	elif l != last_location:
		valid_selection.emit()
		_move_hero(l, false)
	
	# if hero is at location, open its menu
	else:
		if l.location_data is LairData && AlParty.lair_clear_statuses.has(l.location_data.id) && AlParty.lair_clear_statuses[l.location_data.id]:
			invalid_selection.emit()
		else:
			valid_selection.emit()
			save_map()
			AlParty.load_location(l)
			#location_selected.emit(l)

func _on_location_gui_input(_input):
	# if traveling, do nothing
	if traveling:
		return
	
	if Input.is_action_just_pressed("ui_cancel"):
		# TODO: open menu with EQUIPMENT, SKILLS, and SAVE
		%CurrentLocationPanel.hide()
		%MainMenu.show()
		%MainMenu.select(0)
		%MainMenu.grab_focus()
		for location in %Locations.get_children():
			location.focus_mode = Control.FOCUS_NONE
	if Input.is_action_just_pressed("cheat"):
		for location in %Locations.get_children():
			location.show()
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up") || Input.is_action_just_pressed("Left") || Input.is_action_just_pressed("Right"):
		menu_shift.emit()

func _on_main_menu_gui_input(_event):
	if Input.is_action_just_pressed("ui_cancel"):
		%CurrentLocationPanel.show()
		%MainMenu.hide()
		for location in %Locations.get_children():
			location.focus_mode = Control.FOCUS_ALL
		selected_location.grab_focus()

func _on_main_menu_item_activated(index):
	%MainMenu.hide()
	
	if index == 0:
		valid_selection.emit()
		# view and modify equipment
		print("Selected EQUIPMENT")
		%StatusWindow.window_to_open = %StatusWindow.Subwindows.EQUIPMENT
		%StatusWindow.open()
	if index == 1:
		valid_selection.emit()
		# view skills
		print("Selected SKILLS")
		%StatusWindow.window_to_open = %StatusWindow.Subwindows.SKILL
		%StatusWindow.open()
	if index == 2:
		valid_selection.emit()
		file_menu.show()
		file_menu.select(0)
		file_menu.grab_focus()
	if index == 3:
		valid_selection.emit()
		await get_tree().create_timer(0.1).timeout
		%MainMenu.close()
		%ConfirmationMenu.show()
		%ConfirmationMenu.grab_focus()
		%ConfirmationMenu.select(1)
	if index == 4:
		valid_selection.emit()
		await get_tree().create_timer(0.1).timeout
		%MainMenu.close()
		debug_menu.show()
		debug_menu.grab_focus()



func _move_hero(l : Location, resumed : bool):
	for location in %Locations.get_children():
		if location != l:
			location.focus_mode = FOCUS_NONE
	var distance = (l.position - %Player.position).length()
	var travel_time_real = distance / px_per_second
	var travel_days = floor(distance / px_per_day)
	
	player_tween = create_tween()
	player_tween.tween_property(%Player, "position", l.position, travel_time_real)
	time_tween = create_tween()
	time_tween.tween_property(AlParty, "day", AlParty.day + travel_days, travel_time_real)
	
	# if the player has cleared at least one lair and ISN'T resuming movement after a random event,
	# roll for a random event 
	if !resumed && randf_range(0, 1) < distance * event_rate_per_px && AlParty.lairs_cleared >= 1:
		print("Event queued")
		# if the event pool isn't empty:
		if AlParty.event_flags._get_event():
			pass
			
			# queue an event
			event_queued = true
			
			# set the point where the random event will be triggered
			encounter_triggered_at = randf_range(ENCOUNTER_MIN_PROGRESS, ENCOUNTER_MAX_PROGRESS) * distance
		else:
			print("Event pool was empty; can't queue event")
			event_queued = false
	else:
		event_queued = false
	
	traveling = true
	total_distance = distance
	await player_tween.finished
	traveling = false
	last_location = l
	arrived.emit(l)
	AlParty.last_location = last_location.location_data.id
	for location in %Locations.get_children():
		location.focus_mode = FOCUS_ALL

func _on_submenu_closed():
	%MainMenu.show()
	%MainMenu.grab_focus()

func _update_time_panel():
	%TimeLabel.text = "Year %s, Day %s" % [AlParty.year, AlParty.day]

func get_distance_from_origin():
	return (%Player.position - last_location.position).length()

func _choose_event():
	pass

func _trigger_event():
	# "EVENT!" popup
	player_tween.stop()
	time_tween.stop()
	player.play_event_popup()
	await player.event_popup_finished
	
	# save variables
	AlParty.currently_traveling = true
	save_map()
	
	# open event scene
	AlParty.open_event_screen()

func save_map():
	AlParty.player_position = player.position
	AlParty.selected_location = selected_location.location_data.id
	AlParty.last_location = last_location.location_data.id

func build_location_dict():
	location_dictionary = {}
	
	for location in %Locations.get_children():
		location_dictionary.merge({location.location_data.id : location})


func _on_confirmation_menu_item_activated(index):
	valid_selection.emit()
	if index == 0:
		AlParty.open_title_screen()
	if index == 1:
		%ConfirmationMenu.close()
		_on_submenu_closed()


func _on_confirmation_menu_cancelled():
	_on_submenu_closed()

func _on_file_menu_closed():
	%MainMenu.show()
	%MainMenu.select(2)
	%MainMenu.grab_focus()

func _on_file_menu_item_activated(index):
	await AlParty.save_game(AlParty.save_dirs[index])
	Gfx.draw_popup_band("Game saved!", 1.5)
	
	file_menu.close()
