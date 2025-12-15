extends Control
class_name StatusWindow
signal closed
signal valid_selection
signal invalid_selection

enum Subwindows {EQUIPMENT, SKILL}
@export var window_to_open : Subwindows = Subwindows.EQUIPMENT

var equip_menu = load("res://equip_menu.tscn")

@onready var hero_list = %HeroList
@onready var status_panels = %StatusPanels


# Called when the node enters the scene tree for the first time.
func _ready():
	valid_selection.connect(Sfx._on_valid_input)
	invalid_selection.connect(Sfx._on_invalid_input)
	build_hero_list()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func build_hero_list():
	%HeroList.clear()
	
	for h in AlParty.party_data.heroes:
		%HeroList.add_item(h.c_name)
	%HeroList.grab_focus()
	%HeroList.select(0)
	%HeroList.item_selected.emit(0)
	
	%HeroList.show()
	
	for i in AlParty.party_data.party_size():
		status_panels.get_child(i).initialize(AlParty.party_data.heroes[i])	

func _on_hero_list_gui_input(_event):
	if Input.is_action_just_pressed("ui_cancel"):
		self.hide()
		closed.emit()

func _on_submenu_closed():
	for i in AlParty.party_data.party_size():
		status_panels.get_child(i).initialize(AlParty.party_data.heroes[i])	
	%HeroList.show()
	status_panels.show()
	%HeroList.grab_focus()

func _on_hero_list_item_activated(index):
	var close_at_end = true
	
	if window_to_open == Subwindows.EQUIPMENT:
		valid_selection.emit()
		var hero_em = equip_menu.instantiate()
		hero_em.h = AlParty.party_data.heroes[index]
		hero_em.closed.connect(_on_submenu_closed)
		hero_em.initialize(%HeroList.get_selected_items()[0])
		add_child(hero_em)
	elif window_to_open == Subwindows.SKILL:
		var h := AlParty.party_data.heroes[index]
		if h.skills.is_empty() && (!h.has_monster_abilities || h.monster_abilities.is_empty()):
			invalid_selection.emit()
			close_at_end = false
		else:
			valid_selection.emit()
			%SkillDisplayWindow.open(AlParty.party_data.heroes[index])
	
	if close_at_end:
		%HeroList.hide()
		status_panels.hide()

func open():
	print("Showing hero list...")
	build_hero_list()
	%HeroList.grab_focus()
	show()
	pass


func _on_hero_list_item_selected(index):
	for status_panel in status_panels.get_children():
		status_panel.hide()
	status_panels.get_child(index).show()
