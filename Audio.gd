extends AudioStreamPlayer

@export var _cant_select_that_sfx := preload("res://sfx/cant_select_that.wav")
@export var _selection_sfx := preload("res://sfx/selection.wav")

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func _on_battle_unavailable_option_selected():
	stream = _cant_select_that_sfx
	play()

func _on_battle_available_option_selected():
	stream = _selection_sfx
	play()
	print("volume: %s" % volume_db)
