extends Resource
class_name HeroSave

@export var c_name : String
@export var id : String
@export var level : int #current level
@export var xp : int
@export var share : float
@export var battle_count : int

@export var skills : Array[SkillData]
@export var equipped_items : Array[EquipmentData]
@export var monster_abilities : Array[MonsterAbility]

@export var max_hp_m : float
@export var max_mp_m : float

@export var patk_m : float
@export var pdef_m : float
@export var matk_m : float
@export var mdef_m : float
@export var aatk_m : float
@export var adef_m : float

@export var eva_m : float
@export var spd_m : float

func _init(d : HeroData = preload("res://data/heroes/player.tres")):
	c_name = d.c_name
	id = d.id
	level = d.level
	xp = d.xp
	share = d.share
	battle_count = d.battle_count
	
	equipped_items = d.equipped_items
	skills = d.skills
	monster_abilities = d.monster_abilities
	
	max_hp_m = d.max_hp_m
	max_mp_m = d.max_mp_m
	patk_m = d.patk_m
	pdef_m = d.pdef_m
	matk_m = d.matk_m
	mdef_m = d.mdef_m
	aatk_m = d.aatk_m
	adef_m = d.adef_m

static func save_game_path(h_id : String, save_subdir : String) -> String:
	var path := "user://%s/heroes/%s.tres" % [save_subdir, h_id]
	return path

func save_to_file(save_subdir : String):
	ResourceSaver.save(self, save_game_path(id, save_subdir))

static func load_from_file(h_id : String, save_subdir):
	ResourceLoader.load(save_game_path(h_id, save_subdir))	
