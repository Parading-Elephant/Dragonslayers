extends Resource
class_name ItemData

enum DungeonItemEffectTypes { NONE, RESTORE_HP, RESTORE_MP, RESURRECT, CURE_STATUS }
# maybe I should make a "FieldSkillData" class?

@export var c_name : String
@export var id : String
@export_multiline var description : String
@export var usable_in_battle : bool = false
@export var usable_in_dungeon := false
@export var consumed_on_use := true
@export var is_material := false

@export var battle_skill : SkillData

@export var value := 0 # item value; used when selling and as a default store price
@export var icon : Texture2D = preload("res://img/icons/sword_icon.png")
