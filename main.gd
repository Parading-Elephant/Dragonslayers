extends Node

# PACKED SCENES

const OPENING = preload("uid://bbwehlx2o3sfi")
const TITLE_SCREEN = preload("uid://bttylotvbr7p1")

const BATTLE = preload("uid://swq6gqe4600j")
const EVENT = preload("uid://b4j4iqcui6433")
const GAME_OVER = preload("res://game_over.tscn")
const LOOTING = preload("uid://bv470bsusf1q3")
const MAP = preload("uid://c01evbqr2uofy")
const TOWN = preload("uid://b2bw3qbmevurj")

# RESOURCES

@export var CONSTANTS: InitialValues

var map_status: MapStatus
var event_flags: EventFlags
var party: PartyData

# SCENE TRACKING

var current_scene: Node

func _ready() -> void:
	AlParty.main = self
	show_opening()

func end_current_scene() -> void:
	remove_child(current_scene)
	current_scene.queue_free()

func show_opening() -> void:
	#Transition.fade_to_color(Color.WHITE, 0.2)
	#await Transition.fade_complete
	var opening = OPENING.instantiate()
	current_scene = opening
	
	opening.finished.connect(_on_opening_finished)
	
	add_child(opening)

func show_title_screen() -> void:
	Transition.fade_to_color(Color.WHITE, 0.2)
	
	await Transition.fade_complete
	
	var title : TitleScreen = TITLE_SCREEN.instantiate()
	current_scene = title
	
	title.new_game_attempted.connect(_on_title_new_game_attempted)
	title.load_game_attempted.connect(_on_title_load_game_attempted)
	title.quit_attempted.connect(_on_title_quit_attempted)
	
	add_child(title)


func show_game_over() -> void:
	var go := GAME_OVER.instantiate()
	go.finished.connect(_on_game_over_finished)
	return

func _on_opening_finished() -> void:
	end_current_scene()
	show_title_screen()

func _on_game_over_finished(game_over_scene) -> void:
	end_current_scene()
	show_title_screen()

func _on_title_new_game_attempted() -> void:
	#party = CONSTANTS.DEFAULT_PARTY_DATA.duplicate()
	
	end_current_scene()
	AlParty.new_game()

func _on_title_load_game_attempted(file_index: int) -> void:
	end_current_scene()
	AlParty.load_game(AlParty.save_dirs[file_index])

func _on_title_quit_attempted() -> void:
	get_tree().quit()
