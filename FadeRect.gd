extends ColorRect

signal fade_complete

@export var fade_in_on_ready := false
@export var fade_out_on_ready := false

# Called when the node enters the scene tree for the first time.
func _ready():
	if(fade_in_on_ready):
		fade_in()
	elif(fade_out_on_ready):
		fade_out()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func fade_in(t := 1.0):
	var tween = get_tree().create_tween()
	
	tween.tween_property(self, "self_modulate", Color(1, 1, 1, 0), t)
	await tween.finished
	emit_signal("fade_complete")

func fade_out(t := 1.0):
	var tween = get_tree().create_tween()
	
	tween.tween_property(self, "self_modulate", Color(1, 1, 1, 1), t)
	await tween.finished
	emit_signal("fade_complete")
