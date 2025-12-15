extends Control
signal valid_selection
signal invalid_selection
signal menu_shift
signal menu_cancel
signal closed

@export var d : WorkshopData = preload("res://data/towns/workshops/test_workshop.tres")
var material_counts : Dictionary = {}

@onready var main_menu = $MainMenu
@onready var material_menu = $MaterialMenu
@onready var item_count_template = %ItemCountTemplate
@onready var item_counts = $MaterialMenu/ItemCounts
@onready var product_menu = $ProductMenu

@onready var item_description_panel = %ItemDescriptionPanel
@onready var item_description_text = %ItemDescriptionText

var current_material_index := -1

#var material_menu_index_to_inventory_index : Array


# Called when the node enters the scene tree for the first time.
func _ready():
	valid_selection.connect(Sfx._on_valid_input)
	invalid_selection.connect(Sfx._on_invalid_input)
	menu_shift.connect(Sfx._on_menu_shift)
	
	_open_main_menu()
	
	# TODO: handle lack of materials

func initialize(data : WorkshopData):
	d = data


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _open_main_menu():
	main_menu.show()
	main_menu.select(0)
	main_menu.grab_focus()

func _on_main_menu_item_activated(index):
	if index == 0:
		_open_material_menu()
		main_menu.close()
		valid_selection.emit()
	if index == 1:
		pass
	if index == 2:
		valid_selection.emit()
		main_menu.close()
		closed.emit()

func _on_main_menu_cancelled():
	closed.emit()

func _open_material_menu():
	# build material menu
	
	# clear menu
	material_menu.clear()
	for child in item_counts.get_children():
		item_counts.remove_child(child)
	
	# initialize mat count dict.
	material_counts = {}
	for material in d.get_handled_materials():
		material_counts.merge({material.id : 0})
	
	# for each item in the player's inventory:
	for item in AlParty.inventory:
		# if that item is a material and the workshop handles that material
		if item.is_material && d.get_handled_materials().has(item):
			# increment the appropriate material count
			material_counts[item.id] += 1
	
	# for each material the shop handles:
	for item in d.get_handled_materials():
		# add it to the menu
		material_menu.add_item(item.c_name)
		
		# add counter to the menu
		var item_count = item_count_template.duplicate()
		item_count.text = str(material_counts[item.id])
		item_counts.add_child(item_count)
		item_count.show() 
	
	# the usual
	material_menu.show()
	material_menu.select(0)
	material_menu.grab_focus()

func _on_material_menu_item_activated(index):
	if material_counts[d.get_handled_materials()[index].id] > 0:
		material_menu.hide()
		valid_selection.emit()
		
		_open_product_menu(index)
	else:
		invalid_selection.emit()

func _on_material_menu_cancelled():
	_open_main_menu()

func _open_product_menu(index : int):
	item_description_panel.show()
	current_material_index = index
	
	product_menu.clear()
	
	for product in d.get_available_products(current_material_index):
		product_menu.add_item(product.c_name, product.icon)
	
	product_menu.show()
	product_menu.select(0)
	_on_product_menu_item_selected(0)
	product_menu.grab_focus()

func _on_product_menu_item_selected(index):
	# update description panel
	item_description_text.text = d.get_available_products(current_material_index)[index].description
	
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()

func _on_product_menu_item_activated(index : int):
	# delete used material from inventory
	material_counts[d.get_handled_materials()[current_material_index].id] -= 1
	AlParty.inventory.erase(d.get_handled_materials()[current_material_index])
	
	# add crafted item to inventory
	AlParty.inventory.append(d.listings[current_material_index].products[index])
	
	valid_selection.emit()
	product_menu.hide()
	_open_material_menu()


func _on_product_menu_closed():
	item_description_panel.hide()
	_open_material_menu()
