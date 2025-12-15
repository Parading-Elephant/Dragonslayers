extends ItemList
class_name ItemListCustom

signal valid_selection
signal invalid_selection
signal menu_shift
signal menu_cancel
signal closed
signal cancelled

@export var close_on_ui_cancel := true

# Called when the node enters the scene tree for the first time.
func _ready():
	gui_input.connect(_on_gui_input)
	item_selected.connect(_on_item_selected)
	
	valid_selection.connect(Sfx._on_valid_input)
	invalid_selection.connect(Sfx._on_invalid_input)
	menu_shift.connect(Sfx._on_menu_shift)
	menu_cancel.connect(Sfx._on_menu_cancel)
	#menu_cancel

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func _on_gui_input(_input):
	if Input.is_action_just_pressed("ui_cancel"):
		menu_cancel.emit()
		if close_on_ui_cancel:
			cancel()
	
	elif get_selected_items()[0] == 0 && Input.is_action_just_pressed("Up") && item_count > 1:
		await(get_tree().create_timer(0.00).timeout)
		select(item_count - 1)
		item_selected.emit(item_count - 1)
		ensure_current_is_visible()
		#menu_shift.emit()
	elif get_selected_items()[0] == item_count - 1 && Input.is_action_just_pressed("Down") && item_count > 1:
		await(get_tree().create_timer(0.00).timeout)
		select(0)
		item_selected.emit(0)
		ensure_current_is_visible()
		#menu_shift.emit()

func _on_item_selected(_index):
	if Input.is_action_pressed("Up") || Input.is_action_pressed("Down") || Input.is_action_pressed("Left") || Input.is_action_pressed("Right"):
		menu_shift.emit()

func close():
	hide()
	closed.emit()

func cancel():
	close()
	cancelled.emit()

func _on_visibility_changed():
	item_selected.emit(get_selected_items()[0])
