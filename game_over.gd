extends Control
signal finished(game_over_screen)

const QUIT_ALLOWED_TIME := 4.0 #sec
const QUIT_FORCED_TIME := 8.0 #sec
var can_quit := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	grab_focus()
	Transition.fade_into_scene()
	Bgm.change_theme("game_over")
	quit_allowed_timer()
	quit_forced_timer()

func quit_allowed_timer() -> void:
	await get_tree().create_timer(QUIT_ALLOWED_TIME).timeout
	can_quit = true

func quit_forced_timer() -> void:
	await get_tree().create_timer(QUIT_FORCED_TIME).timeout
	quit_to_title()

func quit_to_title() -> void:
	finished.emit(self)

func _on_gui_input(_event) -> void:
	if can_quit:
		if(Input.is_action_just_pressed("ui_accept") || Input.is_action_just_pressed("ui_cancel") || 
				Input.is_action_just_pressed("ui_skip")):
			quit_to_title()
