extends Button
class_name CustomListMenuButton

signal pressed_with_info(index : int)
signal focused_with_info(index : int)

@onready var label = %Label
var index # index within list

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_pressed():
	pressed_with_info.emit(index)

func set_label_text(text : String) -> void:
	label.text = text

func hide_label() -> void:
	label.hide()

func set_label_text_color(color : Color) -> void:
	label.add_theme_color_override("font_color", color)

func set_stylebox(stylebox : StyleBox) -> void:
	add_theme_stylebox_override("normal", stylebox)
	
	# set other styleboxes?
	

func _on_focus_entered():
	focused_with_info.emit(index)
