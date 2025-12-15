extends Control
class_name EquipMenu
signal closed
signal valid_selection
signal invalid_selection
signal menu_shift
signal menu_cancel

var h : HeroData
var corresponding_inventory_indexes : Array[int]

@onready var equipped_item_list := %EquippedItemList

# Called when the node enters the scene tree for the first time.
func _ready():
	valid_selection.connect(Sfx._on_valid_input)
	invalid_selection.connect(Sfx._on_invalid_input)
	menu_shift.connect(Sfx._on_menu_shift)
	%EquippedItemList.grab_focus()
	%EquippedItemList.select(0)
	%EquippedItemList.item_selected.emit(0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func initialize(i : int):
	h = AlParty.party_data.heroes[i]
	_update_equipped_item_list()
	
	#%EquippedItemList.select(0)
	#%EquippedItemList.grab_focus()
	
	%MiniStatusWindow.h = h
	%MiniStatusWindow.update()

func _update_equipped_item_list():
	%EquippedItemList.clear()
	
	for item in h.equipped_items:
		%EquippedItemList.add_item(item.c_name, item.icon)

# returns TRUE if at least one item in list, FALSE otherwise
func _update_equippable_item_list(index) -> bool:
	corresponding_inventory_indexes.clear()
	%EquippableItemList.clear()
	
	if !h.locked_equipment_slots[index]:
		for i in AlParty.inventory.size():
			var item := AlParty.inventory[i]
			var other_armor_of_same_subtype_equipped = false
			
			if item is EquipmentData:
				# if the item is a piece of armor and the hero already has another piece of armor
				# that uses that slot equipped, filter it out
				if index != 0 && item.type == item.EquipmentTypes.ARMOR:
					for j in range(1, 4):
						if (j != index && item.a_subtype == h.equipped_items[j].a_subtype):
							other_armor_of_same_subtype_equipped = true
				
				if ((item.type == item.EquipmentTypes.ACCESSORY && index != 0) || (item.type == item.EquipmentTypes.WEAPON && h.weapon_proficiencies[item.w_class] && index == 0)
					|| (item.type == item.EquipmentTypes.ARMOR && h.armor_proficiencies[item.a_class] && index != 0 && (!other_armor_of_same_subtype_equipped))):
						%EquippableItemList.add_item(item.c_name, item.icon)
						corresponding_inventory_indexes.append(i)
		if %EquippedItemList.get_item_text(%EquippedItemList.get_selected_items()[0]) != "<Empty>":
			%EquippableItemList.add_item("<Unequip>")
	return %EquippableItemList.item_count != 0

func _on_equipped_item_list_item_activated(index):
	var equippable_item_exists := _update_equippable_item_list(index)
	if(!equippable_item_exists):
		invalid_selection.emit()
		return
	
	valid_selection.emit()
	%EquippableItemList.select(0)
	%EquippableItemList.item_selected.emit(0)
	if(%EquippableItemList.get_item_text(0) == "<Unequip>"):
		%DescriptionPanel.hide()
	else:
		%ItemDescription.text = AlParty.inventory[corresponding_inventory_indexes[0]].description
		%DescriptionPanel.show()
	%EquippableItemList.show()
	%EquippedItemList.focus_mode = FOCUS_NONE
	%EquippableItemList.focus_mode = FOCUS_ALL
	%EquippableItemList.grab_focus()

func _on_equippable_item_list_item_activated(index):
	valid_selection.emit()
	var old_item := h.equipped_items[%EquippedItemList.get_selected_items()[0]]
	var selected_item : EquipmentData
	var equippable_selection = %EquippedItemList.get_selected_items()[0]
	
	if %EquippableItemList.get_item_text(index) == "<Unequip>":
		selected_item = AlParty.empty_item
	else:
		selected_item = AlParty.inventory[corresponding_inventory_indexes[index]]
	
	if old_item.c_name != "<Empty>":
		AlParty.inventory.append(old_item)
	h.equipped_items[%EquippedItemList.get_selected_items()[0]] = selected_item
	h.build_final_stats()
	
	AlParty.inventory.erase(selected_item)
	%EquippableItemList.clear()
	%EquippableItemList.hide()
	_update_equipped_item_list()
	%EquippedItemList.select(equippable_selection)
	%EquippedItemList.item_selected.emit(equippable_selection)
	%EquippableItemList.focus_mode = FOCUS_NONE
	%EquippedItemList.focus_mode = FOCUS_ALL
	%EquippedItemList.grab_focus()
	%MiniStatusWindow.update()

func _on_equippable_item_list_item_selected(index):
	if %EquippableItemList.get_item_text(index) != "<Unequip>":
		%ItemDescription.text = AlParty.inventory[corresponding_inventory_indexes[index]].description
		%DescriptionPanel.show()
	else:
		%DescriptionPanel.hide()

func _on_equipped_item_list_item_selected(index):
	if(h.equipped_items[index].c_name == "<Empty>"):
		%DescriptionPanel.hide()
	else:
		%ItemDescription.text = h.equipped_items[index].description
		%DescriptionPanel.show()

func _on_equippable_item_list_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		%EquippableItemList.clear()
		%EquippableItemList.hide()
		%EquippableItemList.focus_mode = FOCUS_NONE
		%EquippedItemList.focus_mode = FOCUS_ALL
		%EquippedItemList.item_selected.emit(equipped_item_list.get_selected_items()[0])
		%EquippedItemList.grab_focus()
	
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up") || Input.is_action_just_pressed("Right") || Input.is_action_just_pressed("Left"):
		menu_shift.emit()

func _on_equipped_item_list_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		hide()
		closed.emit()
		
		queue_free()
	
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()
