extends ItemListCustom

var _patron_ids : Array[String] = []

func add_patron(id : String):
	_patron_ids.append(id)
	add_item(AlParty.patron_dictionary[id].c_name)

func clear_patrons():
	_patron_ids.clear()
	clear()

func get_id(index : int) -> String:
	return _patron_ids[index]

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func _on_item_selected(_index):
	if Input.is_action_pressed("Up") || Input.is_action_pressed("Down") || Input.is_action_pressed("Left") || Input.is_action_pressed("Right"):
		menu_shift.emit()

func _on_gui_input(_input):
	if Input.is_action_just_pressed("ui_cancel"):
		cancelled.emit()
		menu_cancel.emit()
		if close_on_ui_cancel:
			close()
	
	elif get_selected_items()[0] == 0 && Input.is_action_just_pressed("Up") && item_count > 1:
		await(get_tree().create_timer(0.00).timeout)
		select(item_count - 1)
		item_selected.emit(item_count - 1)
		#menu_shift.emit()
	elif get_selected_items()[0] == item_count - 1 && Input.is_action_just_pressed("Down") && item_count > 1:
		await(get_tree().create_timer(0.00).timeout)
		select(0)
		item_selected.emit(0)
		#menu_shift.emit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
