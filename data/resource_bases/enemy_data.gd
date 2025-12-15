extends Resource
class_name EnemyData

enum Elements {NONE = 0, PHYSICAL = 1, FIRE = 2, ICE = 3, LIGHTNING = 4, DARK = 5, LIGHT = 6}

@export_group("Identifiers")
## Display name
@export var c_name : String
## Internal ID
@export var id : String

@export_group("Abilities")
## AI script file
@export var ai_script : AIScript
#@export var uses_new_ai_script := false
#@export var basic_attack : SkillData
#@export var skills : Array[SkillData]
#@export var threshold_skills : Dictionary
##@export var ordered_script : Array[AIStep]
#@export var revenge_skill : SkillData

## States possessed by monster at beginning of battle
@export var innate_states : Array[StateData]

@export_group("Flags")
## Monster phylum (family); determines eligibility for phylum-killing weapons, skills, etc.
@export var phylum : Combatant.Phylums
@export var element_resistances : ElementMultiplierSet = ElementMultiplierSet.new()
@export var ailment_resistances : AilmentMultiplierSet = AilmentMultiplierSet.new()
## Effect triggered on death. I think this might be done via ai_script now?
@export var death_effect : EffectData = null

@export_group("Stats")
@export var level : int
@export var max_hp : int
@export var max_mp : int

@export var patk : int
@export var pdef : int
@export var matk : int
@export var mdef : int
@export var aatk : int
@export var adef : int

@export var eva : int
@export var spd : int

## NONE OF THIS DOES ANYTHING IN THIS GAME; FORWARD-COMPATIBILITY ONLY
@export_group("Rewards")
@export var xp : int
@export var gold : int
@export var number_of_drops : int
@export var item_drops : Array[String]
@export var drop_rates : Array[int]

@export_group("Data")
## Ingame sprite
@export var sprite : Texture
@export var exclude_from_spreadsheet_view : bool = false

func _init(_c_name : String = " a ", _id : String = "", _basic_attack : SkillData = null, 
		_level : int = 0, _max_hp : int = 0, _max_mp : int = 0, 
		_patk : int = 0, _pdef : int = 0, _matk : int = 0, _mdef : int = 0, _aatk : int = 0,
		_adef : int = 0, _eva : int = 0, _spd : int = 0, _xp : int = 0, _gold : int = 0,
		_number_of_drops : int = 0): 
	
	c_name = _c_name
	id = _id
	
	#basic_attack = _basic_attack
	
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
	
	xp = _xp
	gold = _gold
	number_of_drops = _number_of_drops

func has_death_effect() -> bool:
	return death_effect != null
