extends Node
class_name Combatant

signal state_added(state : State)
signal state_removed(state : State)

enum Statuses { Normal, Poison, Bleed, Paralysis }
enum Elements { NONE = 0, FORCE = 1, FIRE = 2, ICE = 3, LIGHTNING = 4, DARK = 5, LIGHT = 6}
#enum StatusResistances { NONE = 0, POISON = 1, BLEED = 2,}
enum Phylums { NONE = 0, HUMAN = 1, BEAST = 2, CORPSE = 3, PHANTOM = 4, DEMON = 5, INANIMATE = 6, DIVINE = 7}

var c_name : String
var id : String

var gender : HeroData.Genders

# stats
var level : int
var max_hp : int
var max_mp : int

var patk : int
var pdef : int
var matk : int
var mdef : int
var aatk : int
var adef : int

var spd : int
var eva : int

#modified stats
func patk_postmod() -> int:
	var result = patk
	for state: State in States:
		if state.modifies_stats:
			result += patk * state.patk_mod
	return result

func pdef_postmod() -> int:
	var result = pdef
	for state: State in States:
		if state.modifies_stats:
			result += pdef * state.pdef_mod
	return result

func matk_postmod() -> int:
	var result = matk
	for state: State in States:
		if state.modifies_stats:
			result += matk * state.matk_mod
	return result

func mdef_postmod() -> int:
	var result = mdef
	for state: State in States:
		if state.modifies_stats:
			result += mdef * state.mdef_mod
	return result

#skills
var basic_attack : SkillData
var skills : Array[SkillData]

#flags
var element_damage_multipliers : ElementMultiplierSet
var ailment_hit_multipliers : AilmentMultiplierSet
var phylum : Phylums
var high_damage_variance : bool
var death_effect : EffectData = null

# Intent
var intent

#
var place : int
var States : Array[State]

# trackers
var hp : int
var mp : int

var status : Statuses
var is_dead: bool
var has_acted_this_round := false

func outgoing_pdmg_multiplier() -> float:
	var mult = 1.0
	
	for state in get_active_states():
		if state.modifies_stats:
			mult = mult * state.outgoing_pdmg_mod
	
	return mult

func incoming_pdmg_multiplier() -> float:
	var mult = 1.0
	
	for state in get_active_states():
		if state.modifies_stats:
			mult = mult * state.incoming_pdmg_mod
	
	return mult

func outgoing_mdmg_multiplier() -> float:
	var mult = 1.0
	
	for state in get_active_states():
		if state.modifies_stats:
			mult = mult * state.outgoing_mdmg_mod
	
	return mult

func incoming_mdmg_multiplier() -> float:
	var mult = 1.0
	
	for state in get_active_states():
		if state.modifies_stats:
			mult = mult * state.incoming_mdmg_mod
	
	return mult

func spd_multiplier() -> float:
	var mult = 1.0
	
	for state in get_active_states():
		if state.modifies_stats:
			mult = mult * state.spd_mod
	
	return mult

func incoming_healing_multiplier() -> float:
	var mult := 1.0
	
	for state in get_active_states():
		if state.modifies_stats:
			mult = mult * state.incoming_healing_mod
	
	return mult

func outgoing_healing_multiplier() -> float:
	var mult := 1.0
	
	for state in get_active_states():
		if state.modifies_stats:
			mult = mult * state.outgoing_healing_mod
	
	return mult

func eva_modifier() -> int:
	var mod := 0
	
	for state in get_active_states():
		if state.modifies_stats:
			mod += state.eva_mod
			
	return mod

func a_eva_modifier() -> int:
	var mod := 0
	
	for state in get_active_states():
		if state.modifies_stats:
			mod += state.a_eva_mod
	
	return mod

func hit_modifier() -> int:
	var mod := 0
	
	for state in get_active_states():
		if state.modifies_stats:
			mod += state.hit_mod
	
	return mod

func incoming_elemental_multiplier(element : ElementMultiplierSet.Elements) -> float:
	var mult = 1.0
	
	for state in get_active_states():
		if state.incoming_elemental_multipliers:
			mult = mult * state.incoming_elemental_multipliers.get_mult(element)
	
	return mult

func outgoing_elemental_multiplier(element : ElementMultiplierSet.Elements) -> float:
	var mult = 1.0
	
	for state in get_active_states():
		if state.outgoing_elemental_multipliers:
			mult = mult * state.outgoing_elemental_multipliers.get_mult(element)
	
	return mult

# Called when the node enters the scene tree for the first time.
func _ready():
	# set HP to maximum HP
	hp = max_hp
	
	# set MP to maximum MP
	mp = max_mp
	
	# set is_dead to false
	is_dead = false

func reduce_hp_by_integer(dmg : int, respect_hp_cap := true):
	# set HP to (curent HP - damage taken) -- use negative numbers for healing
	hp -= dmg
	
	# if respect_hp_cap isn't off, set HP to maximum HP (if lower)
	if(respect_hp_cap):
		hp = min(hp, max_hp)
		
	# finally, if HP is below 0, set HP to 0
	hp = max(hp, 0)

func reduce_hp_by_fraction(divisor : int):
	@warning_ignore("integer_division")
	hp = int(hp / divisor)

func heal(healing : int, respect_hp_cap := true):
	hp += healing
	
	if(respect_hp_cap):
		hp = min(hp, max_hp)

func restore_mp(quantity : int):
	mp += quantity
	mp = min(mp, max_mp)
	mp = max(mp, 0)

func on_receiving_attack_damage(_dmg : int):
	var states_to_remove : Array[State] = []
	
	for state in States:
		if state.ends_on_damage_taken:
			states_to_remove.append(state)
	
	if !states_to_remove.is_empty():
		for state in states_to_remove:
			States.erase(state)

func death_check() -> bool:
	var dead : bool
	# return true if HP is equal to or less than 0, false otherwise
	print("death_check: %s's HP is %s. dead: %s" % [c_name, hp, hp == 0])
	dead = hp <= 0
	
	if dead:
		# TODO: Add support for states that aren't lost on death
		var states_to_remove : Array[State] = []
		
		for state in States:
			if state.ends_on_death:
				states_to_remove.append(state)
		
		for state in states_to_remove:
			States.erase(state)
	
	return dead

func add_state(s : State):
	# if state has rage effect, remove all states with fear effect
	if s.prevents_targeting_allies:
		var states_to_remove : Array[State] = []
		
		for state in States:
			if state.prevents_targeting_enemies:
				states_to_remove.append(state)
		
		for state in states_to_remove:
			States.erase(state)
	
	# if state has fear effect, remove all states with rage effect
	if s.prevents_targeting_enemies:
		var states_to_remove : Array[State] = []
		
		for state in States:
			if state.prevents_targeting_allies:
				states_to_remove.append(state)
		
		for state in states_to_remove:
			state_removed.emit(state)
			States.erase(state)
	
	# remove all states with same id (unless stackable)
	if !s.stackable:
		var states_to_remove := []
		for state in States:
			if state.id == s.id:
				states_to_remove.append(state)
		
		for state in states_to_remove:
			state_removed.emit(state)
			States.erase(state)
	
	States.append(s)

func can_act():
	# return false if dead
	if(is_dead):
		return false
	
	# return false if any status prevents action
	for state in get_active_states():
		if state.prevents_action:
			return false
	
	# otherwise, return true
	return true

func is_afraid() -> bool:
	# if any state prevents targeting enemies, return TRUE
	for state in get_active_states():
		if state.prevents_targeting_enemies:
			return true
	
	# otherwise, return FALSE
	return false

func is_enraged() -> bool:
	# if any state prevents targeting allies, return TRUE
	for state in get_active_states():
		if state.prevents_targeting_allies:
			return true
	
	# otherwise, return FALSE
	return false

func is_embargoed() -> bool:
	# if any state prevents using items, return TRUE
	for state in get_active_states():
		if state.prevents_item_use:
			return true
	
	# otherwise, return FALSE
	return false

func is_silenced() -> bool:
	# if any state prevents using skills, return TRUE
	for state in get_active_states():
		if state.prevents_skill_use:
			return true
	
	# otherwise, return FALSE
	return false

func is_buff_blocked() -> bool:
	for state in get_active_states():
		if state.blocks_buffs:
			return true
	
	return false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func has_state(id : String) -> bool:
	for state in States:
		if state.id == id:
			return true
	
	return false

func get_ailment_count() -> int:
	var count := 0
	
	for state in States:
		if state.type == StateData.Types.AILMENT:
			count += 1
	
	return count

func get_debuff_count() -> int:
	var count := 0
	
	for state in States:
		if state.type == StateData.Types.DEBUFF:
			count += 1
	
	return count

func get_buff_count() -> int:
	var count := 0
	
	for state in States:
		if state.type == StateData.Types.BUFF:
			count += 1
	
	return count

func get_negative_state_count() -> int:
	return get_ailment_count() + get_debuff_count()

func has_death_effect() -> bool:
	if self is EnemyCombatant:
		return self.ai_script.death_action_func != ""
	else:
		return false
	

func is_defeated() -> bool:
	for state in States:
		if state.is_defeated:
			return true
	if is_dead:
		return true
	else:
		return false

func is_hp_under_f(ratio : float) -> bool:
	return (float(hp) / float(max_hp)) <= ratio

func get_active_states() -> Array[State]:
	var active_states : Array[State] = []
	
	for state in States:
		if state.is_active(self):
			active_states.append(state)
	
	return active_states

# Types { NONE, BUFF, DEBUFF, AILMENT }
func count_states_of_type(type : StateData.Types) -> int:
	var c : int = 0
	
	for state in get_active_states():
		if state.type == type:
			c += 1
	
	return c
