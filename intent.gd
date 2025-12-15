extends Node
class_name Intent

var user : Combatant
var target : Combatant
var skill : SkillData

var priority : int
var spd : float

var consumes_item = false
var item_to_consume = null

# variable to adjust when the intent is executed; by default, none
var var_name := ""
# value to set the variable to when the intent is executed
var var_value
var ignores_death : bool

func _init(u : Combatant, t : Combatant, s : SkillData, c_i := false, i_t_c : ItemData = null, v_n : String = "", v_v = null, i_d = false):
	user = u
	target = t
	skill = s
	
	priority = s.priority
	spd = user.spd * user.spd_multiplier() * skill.speed_multiplier
	
	consumes_item = c_i
	item_to_consume = i_t_c
	
	var_name = v_n
	var_value = v_v
	ignores_death = i_d

func as_string() -> String:
	return "%s: %s -> %s" % [user.c_name, skill.c_name, target.c_name]
