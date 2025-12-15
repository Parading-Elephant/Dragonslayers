extends Resource
class_name ShopSave

@export var id : String
#@export var prices : Array[int]
@export var purchase_counts : Dictionary

func _init(d : ShopData = preload("res://data/towns/shops/test_shop.tres")):
	id = d.id
#	prices = d.prices
	purchase_counts = d.purchase_counts

static func save_game_path(h_id : String, save_subdir : String) -> String:
	return "user://%s/shops/%s.tres" % [save_subdir, h_id]

func save_to_file(save_game_subdir : String):
	ResourceSaver.save(self, save_game_path(id, save_game_subdir))

static func load_from_file(s_id : String, save_subdir):
	ResourceLoader.load(save_game_path(s_id, save_subdir))	
