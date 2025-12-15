extends Resource
class_name PatronData

@export var c_name : String
@export var id : String
@export var initial_location_id : String
@export_multiline var prejoin_quote : String = "PLACEHOLDER"
@export_multiline var join_quote : String #NYI
@export var pre_recruit_name : String
#@export var hero_data : HeroData
#@export var share : int
@export var min_fame : int
#@export var level : int
@export var has_attribute : bool
@export var attribute : String
@export var small_portrait : Texture2D
@export var full_portrait : Texture2D

func hero_data() -> HeroData:
	return AlParty.character_dictionary[id]

func share():
	return hero_data().share

func level():
	return hero_data().level

func weapon_proficiencies():
	return hero_data().weapon_proficiencies_as_string

func armor_proficiency():
	return hero_data().armor_proficiency_as_string

func fame_req_met() -> bool:
	return AlParty.fame >= min_fame
