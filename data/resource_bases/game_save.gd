extends Resource
class_name GameSave

#const SAVE_DIR = "user://save.tres"

@export var party : Array[String]
@export var gold : int
@export var fame : int
@export var sin : int
@export var lairs_cleared : int
@export var inventory : Array[ItemData]
#@export var locations : Array[LocationData]
@export var current_location : TownData
@export var patron_locations : Dictionary
@export var patron_met : Dictionary
@export var lair_clear_statuses : Dictionary
@export var location_known_statuses : Dictionary
@export var day : int
@export var year : int
@export var player_position : Vector2
@export var last_location : String

@export var player : HeroData
@export var joe : HeroData
@export var lad : HeroData
@export var fahrenheit : HeroData
@export var dee : HeroData
@export var celsius : HeroData
@export var eleanor : HeroData
@export var fighter1 : HeroData
@export var werdna : HeroData

func save_to_file(save_subdir):
	var save_loc : String = "user://%s/save.tres" % save_subdir
	ResourceSaver.save(self, save_loc)

func load_from_file(save_subdir):
	ResourceLoader.load("%s/save.tres" % [save_subdir], "")	
