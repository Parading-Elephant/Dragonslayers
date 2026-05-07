extends Control
class_name TitleScreen
signal new_game_attempted
signal load_game_attempted(file_index: int)
signal quit_attempted

@onready var file_menu = $FileMenu
@onready var button_container = %ButtonContainer
@onready var load_game = $MarginContainer/ButtonContainer/LoadGame


# Called when the node enters the scene tree for the first time.
func _ready():
	Transition.fade_into_scene(0.2)
	%NewGame.grab_focus()
	Bgm.change_theme("none")
	
	# build file menu
	for i in AlParty.save_dirs.size():
		var save_dir = AlParty.save_dirs[i]
		file_menu.add_item(save_dir)
	file_menu.add_item("Cancel")
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func _on_start_pressed():
	DirAccess.make_dir_absolute("user://heroes")
	
	#AlParty.new_game()
	new_game_attempted.emit()


func _on_swoosh_pressed():
	file_menu.select(0)
	file_menu.show()
	file_menu.grab_focus()

func _on_quit_pressed():
	#get_tree().quit()
	quit_attempted.emit()

func _on_file_menu_cancelled():
	button_container.show()
	load_game.grab_focus()

func _on_file_menu_item_activated(index):
	if index == file_menu.item_count - 1:
		file_menu.cancel()
	else:
		var file_exists := FileAccess.file_exists("user://%s/save.tres" % AlParty.save_dirs[index])
		if file_exists:
			#AlParty.load_game(AlParty.save_dirs[index])
			load_game_attempted.emit()
		else:
			Gfx.draw_popup_band("File doesn't exist!")
