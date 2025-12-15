extends Control
signal finished

# Called when the node enters the scene tree for the first time.
func _ready():
	focus_mode = Control.FOCUS_ALL
	grab_focus()
	%AnimationPlayer.play("opening")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _open_main_menu():
	AlParty.open_title_screen()

func _on_gui_input(event):
	if(Input.is_action_just_pressed("ui_accept") || Input.is_action_just_pressed("ui_cancel") ||
		Input.is_action_just_pressed("ui_skip")):
			_open_main_menu()


func _on_animation_player_animation_finished(_anim_name):
	#await get_tree().create_timer(0.2).timeout
	#_open_main_menu()
	finished.emit()
