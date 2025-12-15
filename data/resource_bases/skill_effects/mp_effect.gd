extends EffectData
class_name MPEffect

enum Types {FLAT = 0, PERCENTILE = 1, STAT = 2}

@export var type := Types.FLAT
@export var flat_restoration := 0
@export var percentile_restoration := 0
@export var user_patk_weight := 0.0
@export var user_matk_weight := 0.0
@export var user_max_hp_weight := 0.0
@export var user_current_hp_weight := 0.0

func mp_restored(u : Combatant, t : Combatant) -> int:
	if type == Types.FLAT:
		return flat_restoration
	elif type == Types.PERCENTILE:
		return floor(t.max_mp * percentile_restoration)
	elif type == Types.STAT:
		return floor(user_patk_weight * u.patk + user_matk_weight * u.matk + user_max_hp_weight * u.max_hp + user_current_hp_weight * u.hp)
	# I am once again asking for you to add a switch statement
	else:
		return 0
