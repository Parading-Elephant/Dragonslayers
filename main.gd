extends Node

@onready var opening: Control = $Opening
@onready var main_menu: Control = $MainMenu

const GAME_OVER = preload("res://game_over.tscn")

func show_title_screen() -> void:
	Transition.fade_to_color(Color.WHITE, 0.2)
	await Transition.fade_complete
	main_menu.show()

func game_over() -> void:
	var go := GAME_OVER.instantiate()
	go.finished.connect(_on_game_over_finished)
	return

func _on_opening_finished() -> void:
	opening.queue_free()
	main_menu.show()

func _on_game_over_finished(game_over_scene) -> void:
	game_over_scene.hide()
	game_over_scene.queue_free()
	main_menu.show()
