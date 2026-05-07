extends Resource
class_name HeroData

enum Elements {NONE = 0, PHYSICAL = 1, FIRE = 2, ICE = 3, LIGHTNING = 4, DARK = 5, LIGHT = 6}
enum CostTypes {MP = 0, HP = 1, FREE = 2}
enum Phylums { NONE = 0, HUMAN = 1, BEAST = 2, CORPSE = 3, PHANTOM = 4, DEMON = 5, INANIMATE = 6, DIVINE = 7}
enum Genders { UNSET = 0, MALE = 1, FEMALE = 2, NEUTRAL = 3 }

const LEVEL_CAP = 50

@export_group("Identifiers")
## Display name
@export var c_name : String
## Internal ID
@export var id : String
## Initial level
@export var level : int #current level
@export var initial_level : int # starting level
@export var exp_requirements : Array[int] = [0,41,100,171,248,332,421,514,612,713,818,925,1036,1150,1266,1385,1507,1630,1756,1884,2014,2146,2279,2415,2553,2692,2833,2975,3119,3265,3412,3560,3710,3862,4015,4169,4324,4481,4639,4799,4959,5121,5284,5448,5613,5780,5947,6116,6286,6457,6628,6801,6975,7150,7326,7503,7681,7859,8039,8220,8401,8584,8767,8952,9137,9323,9510,9697,9886,10075,10266,10457,10649,10841,11035,11229,11424,11620,11816,12014,12212,12411,12610,12811,13012,13213,13416,13619,13823,14027,14233,14439,14645,14852,15060,15269,15478,15688,15899,16110]
## Initial XP -- reset to 0 each level, so should start at 0
@export var xp : int
## Skill learn list; {(int) level : SkillData} or {(int) level : Array[SkillData]} 
@export var skill_learn_list : Dictionary
@export var portrait : Texture2D
## Fraction of gold taken after battle -- USE DECIMAL, NOT INTEGER
@export var share : float
## Pool of quotes pulled from after battle
@export_multiline var loot_quotes : Array[String] = ["DUMMY_1", "DUMMY_2", "DUMMY_3"]
## Quote upon leaving party; NYI
@export_multiline var leave_quote : String #NYI

@export_group("Abilities")
## Skill to use when performing a basic attack; defaults to generic attack if left blank; overwritten by equipped items' basic_attacks
@export var basic_attack : SkillData
## Starting skills
@export var skills : Array[SkillData]
## NONE = 0, DAGGER = 1, SWORD = 2, CLUB = 3, BOW = 4, LANCE = 5, STAFF = 6, AXE = 7}
@export var weapon_proficiencies : Array[bool] = [false, false, false, false, false, false, false, false]
## NONE = 0, LIGHT = 1, MEDIUM = 2, HEAVY = 3. 0 should be unchecked. Characters ought to be able to equip all weights up to and including their highest, so don't do e.g. [false, false, true, true] 
@export var armor_proficiencies : Array[bool] = [false, false, false, false]
## Think this was dummied out?
@export var weapon_proficiencies_as_string : String
## Think this was dummied out?
@export var armor_proficiency_as_string : String
## Whether the character can absorb monster abilities. Should be TRUE for protagonist and FALSE for everyone else
@export var has_monster_abilities : bool = false
## Currently-possessed monster abilities
var monster_abilities : Array[MonsterAbility] = []

@export_group("Flags")
## Gender
@export var gender : Genders
## If TRUE, uses alternate damage variance formula defined in battle.tscn
@export var high_damage_variance := false
## Believe this was dummied out
@export var hikes_share_after_2_battles := false
## If TRUE, prevents unicorn event in Sacred Glave
@export var blocks_unicorn := false
## Total battles thus far
var battle_count := 0

@export_group("Equipment")
@export var equipped_items : Array[EquipmentData] = [preload("res://data/items/equipment/empty.tres"),
	preload("res://data/items/equipment/empty.tres"),
	preload("res://data/items/equipment/empty.tres"),
	preload("res://data/items/equipment/empty.tres")]
@export var locked_equipment_slots : Array[bool] = [false, false, false, false]

#@export_group("Final Stats")
var max_hp : int
var max_mp : int

var patk : int
var pdef : int
var matk : int
var mdef : int
var aatk : int
var adef : int

var eva : int
var spd : int

@export_group("Initial Stats")
@export var max_hp_i : float
@export var max_mp_i : float

@export var patk_i : float
@export var pdef_i : float
@export var matk_i : float
@export var mdef_i : float
@export var aatk_i : float
@export var adef_i : float

@export var eva_i : float
@export var spd_i : float

@export_group("Growths")
@export var max_hp_g : float
@export var max_mp_g : float

@export var patk_g : float
@export var pdef_g : float
@export var matk_g : float
@export var mdef_g : float
@export var aatk_g : float
@export var adef_g : float

@export var eva_g : float
@export var spd_g : float

# Pre-equipment stats
var max_hp_b : float
var max_mp_b : float

var patk_b : float
var pdef_b : float
var matk_b : float
var mdef_b : float
var aatk_b : float
var adef_b : float

var eva_b : float
var spd_b : float

## Misc. stat mods (from events, etc.; not from equipment)
@export_group("Stat Modifiers")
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

#total equipment stats
var max_hp_e : float
var max_mp_e : float

var patk_e : float
var pdef_e : float
var matk_e : float
var mdef_e : float
var aatk_e : float
var adef_e : float

var eva_e : float
var spd_e : float

## Custom ailment/element resistances; usually not used
@export var innate_element_resistances : ElementMultiplierSet
@export var innate_ailment_resistances : AilmentMultiplierSet

func _init(_c_name : String = " ", _id : String = "x", _basic_attack : SkillData = load("res://data/skills/attack.tres"), 
		_level : int = 0, _max_hp : int = 0, _max_mp : int = 0, 
		_patk : int = 0, _pdef : int = 0, _matk : int = 0, _mdef : int = 0, _aatk : int = 0,
		_adef : int = 0, _eva : int = 0, _spd : int = 0, _equipment : Array[EquipmentData] = [preload("res://data/items/equipment/empty.tres"),
	preload("res://data/items/equipment/empty.tres"),
	preload("res://data/items/equipment/empty.tres"),
	preload("res://data/items/equipment/empty.tres")], i_e_r := ElementMultiplierSet.new(),
		i_a_r := AilmentMultiplierSet.new(), _monster_abilites : Array[MonsterAbility] = []):
	
	c_name = _c_name
	id = _id
	
	basic_attack = _basic_attack
	
	level = _level
	max_hp = _max_hp
	max_mp = _max_mp
	
	patk = _patk
	pdef = _pdef
	matk = _matk
	mdef = _mdef
	aatk = _aatk
	adef = _adef
	
	eva = _eva
	spd = _spd
	
	equipped_items = _equipment
	innate_element_resistances = i_e_r
	innate_ailment_resistances = i_a_r

func build_equipment_stats():
	max_hp_e = 0
	max_mp_e = 0
	patk_e   = 0
	pdef_e   = 0
	matk_e   = 0
	mdef_e   = 0
	aatk_e   = 0
	adef_e   = 0
	eva_e    = 0
	spd_e    = 0
	
	for item in equipped_items:
		max_hp_e += item.max_hp_e
		max_mp_e += item.max_mp_e
		patk_e   += item.patk_e
		pdef_e   += item.pdef_e
		matk_e   += item.matk_e
		mdef_e   += item.mdef_e
		aatk_e   += item.aatk_e
		adef_e   += item.adef_e
		eva_e    += item.eva_e
		spd_e    += item.spd_e

func build_base_stats():
	max_hp_b = max_hp_i + (max_hp_g * (level - 1))
	max_mp_b = max_mp_i + (max_mp_g * (level - 1))
	
	patk_b = patk_i + patk_g * (level - 1)
	pdef_b = pdef_i + pdef_g * (level - 1)
	matk_b = matk_i + matk_g * (level - 1)
	mdef_b = mdef_i + mdef_g * (level - 1)
	aatk_b = aatk_i + adef_g * (level - 1)
	adef_b = adef_i + adef_g * (level - 1)

	eva_b = eva_i + eva_g * (level - 1)
	spd_b = spd_i + spd_g * (level - 1) 

func build_final_stats():
	build_base_stats()
	build_equipment_stats()
	
	max_hp = int(max_hp_b + max_hp_e + max_hp_m)
	max_mp = int(max_mp_b + max_mp_e + max_mp_m)
	
	patk = int(patk_b + patk_e + patk_m)
	pdef = int(pdef_b + pdef_e + pdef_m)
	matk = int(matk_b + matk_e + matk_m)
	mdef = int(mdef_b + mdef_e + mdef_m)
	aatk = int(aatk_b + aatk_e + aatk_m)
	adef = int(adef_b + adef_e + adef_m)

	eva = int(eva_b + eva_e + eva_m)
	spd = int(spd_b + spd_e + spd_m)

## Level up the character. If deduct_exp is false, don't consume EXP
func level_up(deduct_exp : bool = true):
	print("Leveling up %s to %s" % [c_name, level + 1])
	if deduct_exp:
		xp -= exp_requirements[level + 1]
	level += 1
	build_base_stats()
	build_final_stats()
	
	# if a skill is learned at this level, add it
	if level in skill_learn_list:
		print("%s [%s] learned %s" % [c_name, level, skill_learn_list[level].c_name])
		skills.append(skill_learn_list[level])
	
	return

func can_level_up() -> bool:
	if level >= LEVEL_CAP:
		return false
	else:
		return xp >= exp_requirements[level + 1]

func force_set_level(new_level : int):
	# doesn't support deleveling
	while level < new_level:
		level_up()

func share_as_string() -> String:
	return "%s%%" % [share * 100]

func modified_element_resistances() -> ElementMultiplierSet:
	var result := innate_element_resistances.duplicate()
	
	for e in equipped_items:
		result = ElementMultiplierSet.combine(result, e.element_resistances)
	
	return result

func modified_ailment_resistances() -> AilmentMultiplierSet:
	var result := innate_ailment_resistances.duplicate()
	
	for e in equipped_items:
		result = AilmentMultiplierSet.combine(result, e.ailment_resistances)
	
	return result

func equip(slot : int, item : EquipmentData):
	if equipped_items[slot].id != "empty":
		AlParty.inventory.append(equipped_items[slot])
	equipped_items[slot] = item

func unequip(slot : int):
	if equipped_items[slot].id == "empty":
		return
	else:
		AlParty.inventory.append(equipped_items[slot])
		equipped_items[slot] = AlParty.item_dictionary["empty"]

func remove_bugged_skills():
	while skills.has(null):
		skills.erase(null)
