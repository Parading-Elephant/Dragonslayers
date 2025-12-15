extends Resource
class_name MonsterAbility

enum Stats { HP, MP, PATK, PDEF, MATK, MDEF, SPD, EVA }

static var MONSTER_SKILL_CAP := 8
const stat_to_str : Dictionary = {Stats.HP : "HP", Stats.MP : "MP", Stats.PATK : "P.ATK", Stats.PDEF : "P.DEF", Stats.MATK : "M.ATK", Stats.MDEF : "M.DEF", Stats.SPD : "SPD", Stats.EVA : "EVA"} 

@export var skill_id : String = ""	# id of skill
@export var stat : Stats 			# stat modified
@export var modifier : int = 0		# value of modifier
@export var lair_id : String		# id of source lair (for saving and loading)

func get_skill() -> SkillData:
	return AlParty.skill_dictionary[skill_id]

func get_skill_name() -> String:
	return get_skill().c_name

func get_stat_modifier_text(absolute := false) -> String:
	if !absolute:
		return "%s %s" % [str(modifier), stat_to_str[stat]]
	else:
		return "%s %s" % [str(abs(modifier)), stat_to_str[stat]]

func _init(s_id : String = "", st : Stats = Stats.HP, mod : int = 0, l_id : String = "") -> void:
	skill_id = s_id
	stat = st
	modifier = mod
	lair_id = l_id
	return
