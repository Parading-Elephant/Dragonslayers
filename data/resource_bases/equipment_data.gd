extends ItemData
class_name EquipmentData

enum EquipmentTypes { NONE = 0, WEAPON = 1, ARMOR = 2, ACCESSORY = 3, }
enum WeaponClasses { NONE = 0, DAGGER = 1, SWORD = 2, CLUB = 3, BOW = 4, LANCE = 5, STAFF = 6, AXE = 7}
enum ArmorClasses { NONE = 0, LIGHT = 1, MEDIUM = 2, HEAVY = 3 }
enum ArmorSubtypes { NONE = 0, TORSO = 1, SHIELD = 2, HEAD = 3, FEET = 4}
# maybe I should make a "FieldSkillData" class?

# basics
## Whether item is weapon, armor, or accessory
@export var type : EquipmentTypes
## Weapon class (dagger, sword, etc.)
@export var w_class : WeaponClasses
## Armor weight class (Light, Medium, Heavy); characters can't equip armor heavier than their proficiency
@export var a_class : ArmorClasses
## Armor type (torso, shield, etc.); characters can't equip two armor pieces of the same type
@export var a_subtype : ArmorSubtypes
## If TRUE, item can only be equipped by specified characters
@export var character_locked := false
## Characters who can equip item; requires character_locked = true
@export var characters : Array[String]

#flags
## If TRUE, replace "Attack" command with specified skill; overrides character-specific special attacks
@export var replaces_basic_attack := false
## Skill which replaces Attack command. Requires replaces_basic_attack to be TRUE
@export var custom_basic_attack : SkillData
#@export var grants_skill := false
#@export var granted_skill : SkillData
## List of skills granted to character in battle
@export var granted_skills : Array[SkillData]
## List of states granted to character at start of battle
@export var innate_states : Array[StateData] = []

# stats
@export var max_hp_e := 0 
@export var max_mp_e := 0 
@export var patk_e   := 0 
@export var pdef_e   := 0 
@export var matk_e   := 0 
@export var mdef_e   := 0 
@export var aatk_e   := 0 
@export var adef_e   := 0 
@export var eva_e    := 0 
@export var spd_e    := 0

# resistances
# { NONE = 0, FORCE = 1, FIRE = 2, ICE = 3, LIGHTNING = 4, DARK = 5, LIGHT = 6}
@export var element_resistances : ElementMultiplierSet = ElementMultiplierSet.new()
@export var ailment_resistances : AilmentMultiplierSet = AilmentMultiplierSet.new()

func _init():
	pass

## Returns TRUE if item grants innate states, FALSE otherwise
func has_innate_states() -> bool:
	return !innate_states.is_empty()

## Returns TRUE of item grants skills, FALSE otherwise
func has_skills() -> bool:
	return !granted_skills.is_empty()
