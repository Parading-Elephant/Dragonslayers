extends Control
@onready var text_edit = $TextEdit

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_gui_input(event):
	if Input.is_key_pressed(KEY_ESCAPE):
		# close menu
		self.hide()
	
	pass # Replace with function body.

func _on_focus_entered():
	# pass focus to text-editing window
	text_edit.grab_focus()

func _on_text_edit_text_submitted(new_text):
	print(text_edit.text)
	# get item id from sent text
	var item_id : String = text_edit.text
	# add item to inventory
	AlParty.obtain_item(item_id)
	# clear text
	text_edit.clear()
	return


func _on_text_edit_focus_exited():
	hide()
