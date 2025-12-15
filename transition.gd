extends ColorRect
signal fade_complete

const FADE_TIME := 0.5
var default_color : Color = Color.WHITE

# Called when the node enters the scene tree for the first time.
func _ready():
	z_index = 1
	color = default_color
	position = Vector2(0, 0)
	size = Vector2(832, 640)
	print(position)
	print(size)
	hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func fade_to_color(color : Color, time := FADE_TIME):
	self_modulate = Color(color, 0)
	show()
	print("Fading to color...")
	var tween = create_tween()
	
	tween.tween_property(self, "self_modulate", Color(color, 1), time)
	await tween.finished
	fade_complete.emit()

func fade_into_scene(time := FADE_TIME):
	self_modulate = Color(self_modulate, 1)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(self, "self_modulate", Color(self_modulate, 0), time)
	await tween.finished
	hide()
	fade_complete.emit()
