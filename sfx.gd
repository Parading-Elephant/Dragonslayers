extends AudioStreamPlayer

var id_sound_dict : Dictionary = {
	"valid_selection" : preload("res://sfx/selection.wav"),
	"invalid_selection" : preload("res://sfx/cant_select_that.wav"),
	"cancel" : preload("res://sfx/cancel.mp3"),
	"shift" : preload("res://sfx/shift.wav"),
	"coin" : preload("res://sfx/coin_sound.wav"),
	"coin_player" :  preload("res://sfx/coin_player.wav"),
	"looting_item_appear" : preload("res://sfx/looting_item_appear.wav"),
}

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func play_sound(id : String, _loop := false):
	var stream_test = id_sound_dict[id]
	stream = id_sound_dict[id]
	play()

func _on_invalid_input():
	play_sound("invalid_selection")

func _on_valid_input():
	play_sound("valid_selection")

func _on_menu_shift():
	play_sound("shift")

func _on_menu_cancel():
	play_sound("cancel")
