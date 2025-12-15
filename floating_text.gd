extends Marker2D

enum SublabelPresets { RESIST, WEAK }

# Desired behavior:
# Slowly rises
# Opacity remains at 100% for half a second, then fades to 0% over one second
# Cleared from memory after 1.55 seconds
# Normal hits are white, critical hits are red, misses are grey

var Text
var Value #text to show
var Text_Color = Color.WHITE
var _delete_timer
var _fade_begin_timer
@export var _delta_y: int = -60 #number of pixels text rises
@export var duration: float = 1.5 #total duration of text in seconds

# Called when the node enters the scene tree for the first time.
func _ready():
	# assign member nodes to variables
	Text = $Label
	_delete_timer = $DeleteTimer
	_fade_begin_timer = $FadeBeginTimer
	
	# set text
	
	Text.text = str(Value)
	Text.self_modulate = Text_Color
	
	# create timers
	_fade_begin_timer.start()
	#_delete_timer.start()
	
	# tween upward
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(Text, "position:y", _delta_y, 1.5).as_relative()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func set_text(text):
	Text.text = str(text)

func _on_fade_begin_timer_timeout():
	print("Fading popup...")
	var tween = create_tween()
	tween.tween_property(Text, "self_modulate", Color(Text.self_modulate, 0), 0.8)
	
	var tween2 = create_tween()
	tween2.tween_property(%SubLabel, "self_modulate", Color(%SubLabel.self_modulate, 0), 0.8)

func _on_delete_timer_timeout():
	queue_free()

@warning_ignore("shadowed_variable_base_class")
func set_sub_label(text : String, color : Color, visible := true) -> void:
	var sublabel = %SubLabel
	
	sublabel.text = text
	sublabel.self_modulate = color
	if(visible):
		sublabel.show()

#func set_sublabel_preset(preset : SublabelPresets):
#	match preset:
#		SublabelPresets.RESIST:
#			set_sub_label("RESIST", Color.BLUE)
