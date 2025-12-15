extends PanelContainer
class_name CustomListMenu

enum Sides { HEROES, MONSTERS }

@onready var options = $MarginContainer/ScrollContainer/MarginContainer/Options

@onready var scroll_sfx = $ScrollSFX
@onready var cancel_sfx = $CancelSFX
@onready var invalid_sfx = $InvalidSFX


const CUSTOM_LIST_MENU_BUTTON = preload("res://scenes/ui_components/custom_list_menu_button.tscn")

const DISABLED_MENU_OPTION_STYLEBOX = preload("res://disabled_menu_option_stylebox.tres")

var corresponding_indices : Array[int] = []
#var memory : int = 0
var _current_selection : int
var targeted_side : Sides

#@export var vertical_wrap := true
signal option_activated(index : int)
signal option_focused(index : int)
signal cancelled

# Called when the node enters the scene tree for the first time.
func _ready():
	if get_option_count() > 0:
		initialize()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func initialize():
	var option_count : int = get_option_count()
	var columns : int = get_column_count()
	
	for i in option_count:
		var button : CustomListMenuButton = options.get_child(i)
		
		# set button index
		button.index = i
		
		var neighbor_top_index := (i-columns) % option_count
		var neighbor_bottom_index := (i+columns) % option_count
		var neighbor_left_index := i-1
		var neighbor_right_index := (i+1) % option_count
		
		button.set_focus_neighbor(SIDE_TOP, options.get_child(neighbor_top_index).get_path())
		button.set_focus_neighbor(SIDE_BOTTOM, options.get_child(neighbor_bottom_index).get_path())
		
		if columns > 1:
			button.set_focus_neighbor(SIDE_RIGHT, options.get_child(neighbor_right_index).get_path())
			button.set_focus_neighbor(SIDE_LEFT, options.get_child(neighbor_left_index).get_path())
			
		
		## For now, just allow looping -- gridcontainer might take care of the rest LOL NOPE
		#if i == 0:
			#button.set_focus_neighbor(SIDE_TOP, options.get_child(i-1).get_path())
		#if i == get_option_count() - 1:
			#button.set_focus_neighbor(SIDE_BOTTOM, options.get_child(0).get_path())
		
		
		button.pressed_with_info.connect(_on_button_pressed)
		button.focused_with_info.connect(_on_button_focused)
		button.gui_input.connect(_on_gui_input)

func assume_focus_memory(index : int) -> void:
	if index < get_option_count():
		options.get_child(index).grab_focus()
	else:
		printerr("custom_list_menu.assume_focus(): cursor memory set to %s but only %s options exist" % [index, get_option_count()])
		options.get_child(0).grab_focus()

func get_option_count() -> int:
	return options.get_child_count()

func get_column_count() -> int:
	return options.columns

func set_column_count(columns : int) -> void:
	options.columns = columns

func get_option(index : int) -> CustomListMenuButton:
	return options.get_child(index)

func add_option(option : CustomListMenuButton) -> void:
	options.add_child(option)

func add_option_from_string(button_text : String, label : String = "") -> void:
	var button = CUSTOM_LIST_MENU_BUTTON.instantiate()
	
	options.add_child(button)
	button.text = button_text
	
	if label == "":
		button.label.hide()
	else:
		button.set_label_text(label)
	

func build_skill_menu_from_combatant(c : Combatant) -> void:
	for skill : SkillData in c.skills:
		var button = CUSTOM_LIST_MENU_BUTTON.instantiate()
		add_option(button)
		
		button.text = skill.c_name
		button.icon = skill.icon
		
		# get sublabel from skill cost, disable if too expensive
		if skill.cost_type == skill.CostTypes.FREE:
			button.hide_label()
		elif skill.cost_type == skill.CostTypes.MP:
			button.set_label_text("%s" % skill.cost_value)
			
			if skill.cost_value > c.mp:
				#button.disabled = true
				# this is handled in battle.gd
				button.set_stylebox(DISABLED_MENU_OPTION_STYLEBOX)
				button.set_label_text_color(Color.INDIAN_RED)
			else:
				button.set_label_text_color(Color.AZURE)
		elif skill.cost_type == skill.CostTypes.HP:
			button.set_label_text("%s" % skill.cost_value)
			
			if skill.cost_value >= c.hp:
				#button.disabled = true
				button.set_stylebox(DISABLED_MENU_OPTION_STYLEBOX)
				button.set_label_text_color(Color.INDIAN_RED)
			else:
				button.set_label_text_color(Color.ORANGE)
		
		# disable button if skill violates fear/rage taboo
		if skill.targets_ally() && c.is_enraged():
			#button.disabled = true
			button.set_stylebox(DISABLED_MENU_OPTION_STYLEBOX)
		if skill.targets_enemy() && c.is_afraid():
			#button.disabled = true
			button.set_stylebox(DISABLED_MENU_OPTION_STYLEBOX)

	initialize()

func update_skill_menu(c : Combatant) -> void:
	# TODO: support for skills added/lost mid-combat?
	
	return

func build_item_use_menu(items : Array[ItemData]) -> void:
	for i in items.size():
		var item : ItemData = items[i]
		
		if item.usable_in_battle:
			corresponding_indices.append(i)
			
			var button = CUSTOM_LIST_MENU_BUTTON.instantiate()
			add_option(button)
			
			button.hide_label()
			button.text = item.c_name 
			button.icon = item.icon
	
	initialize()

func _on_button_pressed(index : int):
	option_activated.emit(index)

func _on_button_focused(index : int):
	option_focused.emit(index)
	scroll_sfx.play()
	_current_selection = index

func hide_sublabels() -> void:
	for option in options.get_children():
		option.label.hide()

func _on_gui_input(event):
	if Input.is_action_just_pressed("ui_cancel"):
		cancelled.emit()
	
	if Input.is_action_just_pressed("ui_accept") && options.get_child(_current_selection).disabled:
		invalid_sfx.play()
