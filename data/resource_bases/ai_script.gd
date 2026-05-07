extends Resource
class_name AIScript

enum ActionTypes { MAIN, START, END, DEATH }

# number of actions per turn
@export var action_count := 1

# generic skill list for random() and in_order()
@export var skills : Array[SkillData]
# generic skill list for random() when use_alt_list is true
@export var skills_alt : Array[SkillData]
# if TRUE, use alternate skill list
var use_alt_skill_list := false

# array of AISteps -- my workaround for godot's 1D-only arrays
# DO NOT USE in_order_2D(); editing skills_2D is a nightmare and random() works better anyway
# if you want in_order_2D()-style behavior, just hardcode it in the enemy's script; believe it or not, it's faster
@export var skills_2D : Array[AIStep]
@export var skills_2D_alt : Array [AIStep]
# chance to reroll if random() picks the same skill twice in a row; default 1.0 (100%)
@export var random_reroll_rate := 1.0
# skill/AI step to return to after looping; almost always 0, but some enemies use special skills on turn 1
@export var post_loop_index := 0

# last-used skill
var last_used_skill : SkillData = null
# index thereof, if any; used in in_order()
var last_used_skill_index : int = -1

# name of initial AI routine script
@export var func_name := "random"
# name of section action's initial AI function
@export var func2_name := "random"

@export var extra_action_at_round_end := false
@export var round_end_func_name := ""
@export var death_action_func := ""

# name of current targeting algorithm; updated by in_order_2D substeps
@export var targeting_algorithm : String = "none"
var target_id : String
var pretargeted_combatant : Combatant

var flag_a := false
var flag_b := false
var flag_c := false
var flag_d := false

var counter_a := 0
var counter_b := 0
var counter_c := 0
var counter_d := 0

var var_a = null
var var_b = null
var var_c = null
var var_d = null

#static var st_flag_w := false
#static var st_flag_x := false
#static var st_flag_y := false
#static var st_flag_z := false

#static var st_counter_w := 0
#static var st_counter_x := 0
#static var st_counter_y := 0
#static var st_counter_z := 0

#static var st_var_w = null
#static var st_var_x = null
#static var st_var_y = null
#static var st_var_z = null

var intent_var_name : String
var intent_var_value

func set_on_action_executed(variable : String, value) -> void:
	intent_var_name = variable
	intent_var_value = value

# get intent via current ai routine
func get_intent(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], turn : int, type : ActionTypes = ActionTypes.MAIN) -> Intent:
	targeting_algorithm = "none"
	
	var s : SkillData
	var t : Combatant
	var pick : SkillData
	
	intent_var_name = ""
	intent_var_value = null
	
	var ignores_death := (type == ActionTypes.DEATH)
	
	if type == ActionTypes.MAIN:
		pick = call(func_name, u, allies, enemies, turn)
	elif type == ActionTypes.END:
		pick = call(round_end_func_name, u, allies, enemies, turn)
	elif type == ActionTypes.DEATH:
		pick = call(death_action_func, u, allies, enemies, turn)
	
	if pick == null:
		return null
	
	if type == ActionTypes.MAIN:
		last_used_skill = pick
	
	s = pick
	
	# if targeting algorithm wasn't set by script, set it based on skill details
	if targeting_algorithm == "none":
		if (s.targeting_type == SkillData.TargetingTypes.ALLY_ALL ||
			s.targeting_type == SkillData.TargetingTypes.ALLY_ONE ||
			s.targeting_type == SkillData.TargetingTypes.ALLY_RANDOM):
			
			targeting_algorithm = "target_random_ally"
		
		elif (s.targeting_type == SkillData.TargetingTypes.ENEMY_ALL ||
			s.targeting_type == SkillData.TargetingTypes.ENEMY_ONE ||
			s.targeting_type == SkillData.TargetingTypes.ENEMY_RANDOM):
				
			targeting_algorithm = "target_random_enemy"
		
		elif (s.targeting_type == SkillData.TargetingTypes.SELF):
			
			targeting_algorithm = "target_self"
		
		else:
			print("oops")
	
	t = _get_target(u, allies, enemies)
	print("TARGET SELECTED: %s" % t.c_name)
	
	return Intent.new(u, t, s, false, null, intent_var_name, intent_var_value, ignores_death)

func advance_set_target(t : Combatant):
	targeting_algorithm = "target_specific_combatant"
	pretargeted_combatant = t

func set_targeting_mode(alg : String, id : String = ""):
	targeting_algorithm = alg
	target_id = id

func _get_target(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]) -> Combatant:
	return call(targeting_algorithm, u, allies, enemies)

func random(_u : Combatant, _allies : Array[EnemyCombatant], _enemies : Array[HeroCombatant], _round : int, reroll_repeats := true) -> SkillData:
	# set skill list based on use_alt
	var sk_list
	
	if use_alt_skill_list:
		sk_list = skills_alt
	else:
		sk_list = skills
	
	# get a random skill from skills
	var pick = sk_list.pick_random()
	
	# if the enemy has used a skill and it was the same skill that was just picked, reroll once:
	if reroll_repeats && last_used_skill && last_used_skill == pick:
		# note that it may pick the same skill again
		pick = sk_list.pick_random()
	
	# return result
	return pick

func in_order(_u : Combatant, _allies : Array[EnemyCombatant], _enemies : Array[HeroCombatant], _round : int) -> SkillData:
	# start with the index of the last-used skill plus one
	var index := last_used_skill_index + 1
	
	# if that index is invalid, go back to post-loop index (typically 0)
	if index >= skills.size():
		index = post_loop_index - 1
	
	last_used_skill_index = index
	return skills[index]

func in_order_2D(_u : Combatant, _allies : Array[EnemyCombatant], _enemies : Array[HeroCombatant], _round : int, i := last_used_skill_index) -> SkillData:
	var pick : SkillData
	
	var current_step = i+1
	if current_step >= skills_2D.size():
		current_step = post_loop_index - 1
	
	pick = skills_2D[current_step].select()
	last_used_skill_index = current_step
	
	return pick

func in_order_2D_alt(_u: Combatant, _allies: Array[EnemyCombatant], _enemies : Array[HeroCombatant], _round : int, i := last_used_skill_index) -> SkillData:
	var pick : SkillData
	
	var current_step = i+1
	if current_step >= skills_2D.size():
		current_step = post_loop_index - 1
	
	pick = skills_2D_alt[current_step].select()
	last_used_skill_index = current_step
	
	return pick

func pass_turn(_u: Combatant, _allies: Array[EnemyCombatant], _enemies: Array[HeroCombatant], _round : int):
	return AlParty.skill_dictionary["pass"]

func _get_living_members(arr : Array) -> Array[Combatant]:
	var living_combatants : Array[Combatant] = []
	
	for combatant in arr:
		if !combatant.is_dead:
			living_combatants.append(combatant)
	
	return living_combatants

func _get_dead_members(arr : Array) -> Array[Combatant]:
	var dead_combatants : Array[Combatant] = []
	for combatant in arr:
		if combatant.is_dead:
			dead_combatants.append(combatant)
	
	return dead_combatants

func _get_actionable_members(arr : Array) -> Array[Combatant]:
	var actionable_combatants : Array[Combatant] = []
	for combatant in arr:
		if combatant.can_act():
			actionable_combatants.append(combatant)
	
	return actionable_combatants

func _get_gender_members(arr : Array, target_gender : HeroData.Genders):
	var matching_combatants : Array[Combatant] = []
	for combatant in arr:
		if combatant.gender == target_gender:
			matching_combatants.append(combatant)
	return matching_combatants

func _get_members_with_state(arr : Array, target_state : String):
	var matching_combatants : Array[Combatant] = []
	for combatant in arr:
		if combatant.has_state(target_state):
			matching_combatants.append(combatant)
	
	return matching_combatants

func _get_members_without_state(arr : Array, filter_state : String):
	var matching_combatants : Array[Combatant] = []
	for combatant in arr:
		if !combatant.has_state(filter_state):
			matching_combatants.append(combatant)
	
	return matching_combatants

func _get_members_with_id(arr : Array, filter_id : String):
	var matching_combatants : Array[Combatant] = []
	for combatant in arr:
		if combatant.id == filter_id:
			matching_combatants.append(combatant)
	
	return matching_combatants

func target_random_enemy(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]) -> Combatant:
	var arr := _get_living_members(enemies)
	return arr.pick_random()

func target_random_ally(_u : Combatant, allies : Array[EnemyCombatant], _enemies : Array[HeroCombatant]) -> Combatant:
	var arr := _get_living_members(allies)
	return arr.pick_random()

func target_random_nonself_ally(_u : Combatant, allies : Array[EnemyCombatant], _enemies : Array[HeroCombatant]) -> Combatant:
	var arr := allies.duplicate()
	arr.erase(self)
	
	return arr.pick_random()
	
func target_low_hp_enemy(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]) -> Combatant:
	var arr := _get_living_members(enemies)
	arr.sort_custom(_sort_low_hp)
	
	return arr[0]

func target_high_hp_enemy(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]) -> Combatant:
	var arr := _get_living_members(enemies)
	arr.sort_custom(_sort_high_hp)
	
	return arr[0]

func target_male_enemy(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]) -> Combatant:
	var arr := _get_living_members(_get_gender_members(enemies, HeroData.Genders.MALE))
	
	return arr.pick_random()

func target_female_enemy(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]) -> Combatant:
	var arr := _get_living_members(_get_gender_members(enemies, HeroData.Genders.FEMALE))
	
	return arr.pick_random()

func sort_by_lowest_hp(arr : Array) -> Array:
	var sorted_arr = arr.duplicate()
	sorted_arr.sort_custom(_sort_low_hp)
	
	return sorted_arr

func sort_by_highest_hp(arr : Array) -> Array:
	var sorted_arr = arr.duplicate()
	sorted_arr.sort_custom(_sort_high_hp)
	
	return sorted_arr
	
func _sort_low_hp(a : Combatant, b : Combatant):
	return b.hp > a.hp

func _sort_high_hp(a : Combatant, b : Combatant):
	return b.hp < a.hp

func target_helpless_enemy(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]) -> Combatant:
	var helpless_combatants : Array[Combatant] = []
	
	for combatant in _get_living_members(enemies):
		if !combatant.can_act():
			helpless_combatants.append(combatant)
	
	return helpless_combatants.pick_random()

func target_self(u : Combatant, _allies : Array[EnemyCombatant], _enemies : Array[HeroCombatant]):
	return u

func target_enemy_with_state(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]):
	return _get_members_with_state(enemies, target_id).pick_random()

func target_enemy_without_state(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]):
	return _get_members_without_state(enemies, target_id).pick_random()

func target_ally_with_state(_u : Combatant, allies: Array[EnemyCombatant], _enemies: Array[HeroCombatant]):
	return _get_members_with_state(allies, target_id).pick_random()

func target_ally_without_state(_u : Combatant, allies: Array[EnemyCombatant], _enemies: Array[HeroCombatant]):
	return _get_members_without_state(allies, target_id).pick_random()

func target_specific_combatant(_u : Combatant, _allies : Array[EnemyCombatant], enemies : Array[HeroCombatant]):
	return pretargeted_combatant


func _count_dead_allies(allies : Array[EnemyCombatant]) -> int:
	var count = 0
	
	for c in allies:
		if c.is_dead:
			count += 1
	
	return count

func _count_dead_enemies(enemies : Array[HeroCombatant]) -> int:
	var count = 0
	
	for c in enemies:
		if c.is_dead:
			count+= 1
	
	return count

func _count_heroes_with_state(heroes : Array[HeroCombatant], state_id : String) -> int:
	var count = 0
	
	for c in heroes:
		if c.has_state(state_id):
			count += 1
	
	print("%s heroes have %s" % [count, state_id])
	return count

### INDIVIDUAL ENEMY SCRIPTS BELOW THIS POINT

@warning_ignore("shadowed_global_identifier")
func z_template(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_ai_test_enemy(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	return AlParty.skill_dictionary["summon_test"]

@warning_ignore("shadowed_global_identifier")
func z_ai_test_enemy_end(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	return AlParty.skill_dictionary["attack"]

@warning_ignore("shadowed_global_identifier")
func z_basilisk(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if it's been at least three turns since the last use of Gaze, 50% chance to use Gaze
	counter_a += 1
	if counter_a >= 3 && randf() > 0.5:
		counter_a = 0
		return AlParty.skill_dictionary["gaze_petrify"]
	# otherwise, if no more than two party members are poisoned, 33% chance to use Miasma
	elif randf() > 0.67 && _count_heroes_with_state(enemies, "poison") <= 2:
		return AlParty.skill_dictionary["miasma"]
	# otherwise, use a random skill
	else:
		return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_boeotian_serpent(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_cockatrice(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if the cockatrice used Deep Breath last turn, use Cock's Crow (petrification)
	if u.has_state("charge_invis"):
		return AlParty.skill_dictionary["cocks_crow"]
	
	# otherwise, if at least one round has passed, 34% chance to charge up for Cock's Crow
	elif round >= 2 && randf() > 0.66:
		return AlParty.skill_dictionary["deep_breath"]
	
	# otherwise, use a basic attack (might switch to Peck: Damage + Blind)
	else:
		return AlParty.skill_dictionary["attack"]

func z_centaur(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if !u.has_state("hit_up") && !u.is_enraged() && randf() > 0.4:
		return AlParty.skill_dictionary["focus"]
	else:
		return random(u, allies, enemies, round)

func z_centaur_death(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	match u.place:
		0:
			return AlParty.skill_dictionary["_ravaged_hall_summon_wave_2"]
		1:
			return AlParty.skill_dictionary["_ravaged_hall_summon_wave_3"]
		2:
			return AlParty.skill_dictionary["_ravaged_hall_summon_wave_3"]
		_:
			return null

func z_nessus(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	return in_order_2D(u, allies, enemies, round)

func z_fury_tisiphone(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if(u.is_hp_under_f(0.5)):
		use_alt_skill_list = true
	else:
		use_alt_skill_list = false
	
	return random(u, allies, enemies, round)
func z_fury_maegara(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if u.count_states_of_type(StateData.Types.DEBUFF) > 0:
		use_alt_skill_list = true
	else:
		use_alt_skill_list = false
	
	return random(u, allies, enemies, round)
	
func z_fury_alecto(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if u.count_states_of_type(StateData.Types.AILMENT) > 0:
		use_alt_skill_list = true
	else:
		use_alt_skill_list = false
	
	return random(u, allies, enemies, round)

func z_gargoyle(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if u.is_hp_under_f(0.5) && !flag_a:
		use_alt_skill_list = true
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["harmward"] # might change this to something that boosts M.DEF only
	else:
		return random(u, allies, enemies, round)

func z_hand(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if round != 0 && round % 8 == 0:
		flag_a = true
	if flag_a:
		set_on_action_executed("flag_a", false)
		return AlParty.skill_dictionary["meteor_knuckle"]
	return random(u, allies, enemies, round)

func z_headless_horseman(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	counter_a += 1
	counter_b += 1
	# if below half health and hasn't used Decapitate yet, use Decapitate
	if !flag_a && u.max_hp < u.hp * 0.5:
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["decapitate"]
	# otherwise, if hasn't used Spur in 4+ turns, 50% chance to use Spur
	if counter_a > 4 && randf() > 0.5:
		set_on_action_executed("counter_a", 0)
		return AlParty.skill_dictionary["spur"]
	
	# otherwise, if hasn't used Wail in 4+ turns, 50% chance to use Wail
	if counter_b > 4 && randf() > 0.5:
		set_on_action_executed("counter_b", 0)
		return AlParty.skill_dictionary["wail"]
		
	# otherwise, use a random attack skill out of [Charge, Trample, Vampall, Impale]
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_lion_raging(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if Regal Lion is dead and Eater of Men hasn't been used yet:
	if !flag_a && _count_dead_allies(allies) == 1:
		# use Eater of Men
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["eater_of_men"]
	else:
		return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_lion_regal(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if Raging Lion is dead and King of Beasts hasn't been used yet, use King of Beasts:
	if !flag_a && _count_dead_allies(allies) == 1:
		# use King of Beasts
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["king_of_beasts"]
	
	# if it isn't the first turn and Roar wasn't used last turn, 1/3 chance to use Roar
	if round != 1 && !flag_b && randf() < 0.33:
		set_on_action_executed("flag_b", true)
		return AlParty.skill_dictionary["roar"]
	
	flag_b = false
	
	return random(u, allies, enemies, round)


@warning_ignore("shadowed_global_identifier")
func z_manticore(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if !flag_a && randf() < 0.25:
		set_on_action_executed("flag_a", true)
		
		# 2/3 chance to auto-target Dee if present
		if _get_members_with_id(enemies, "dee").size() != 0 && randf() < 0.66:
			advance_set_target(_get_members_with_id(enemies, "dee")[0])
		return AlParty.skill_dictionary["taunt"]
		
	
	flag_a = false
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_mantis(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if spider is dead, use berserk script
	if allies[0].is_dead:
		# use War Dance if it hasn't been used already
		if !flag_a:
			set_on_action_executed("flag_a", true)
			return AlParty.skill_dictionary["war_dance"]
		else:
			return in_order_2D(u, allies, enemies, round)
	
	# otherwise, if any character is disabled, use Reap on them
	for enemy in _get_living_members(enemies):
		if !enemy.can_act():
			targeting_algorithm = "target_helpless_enemy"
			return AlParty.skill_dictionary["reap"]
	
	# otherwise, use generic script
	targeting_algorithm = "target_random_enemy"
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_pan(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# on even-numbered (fear) turns:
	if round % 2 == 0:
		# 100% chance to summon satyrs on Turn 2
		if round == 2:
			set_on_action_executed("flag_a", true)
			return AlParty.skill_dictionary["calling_tune"]
		
		# if satyrs have been dead for at least a full turn, 80% chance to resummon
		if !flag_a && randf() < 0.8:
			return AlParty.skill_dictionary["calling_tune"]
		
		# if satyrs are dead, set Flag A to enable resummoning next turn
		if flag_a && _get_living_members(allies).size() == 1:
			flag_a = false
		
		# if neither P.ATK nor P.DEF is buffed, 50% chance to cast either Brave Song or Stout Song
		if !u.has_state("patk_up") && !u.has_state("pdef_up"):
			return AlParty.skill_dictionary[["stout_song", "brave_song"].pick_random()]
		
		# otherwise, use Concentrate
		return AlParty.skill_dictionary["concentrate"]
	else:
		# if didn't use Concentrate last turn, 1/2 chance to use Sacred Wine or Spoiled Wine (note: slower than Satyrs)
		if !u.has_state("concentrating"):
			return AlParty.skill_dictionary[["spoiled_wine", "lullaby"].pick_random()]
		# otherwise, use Kick or Gale Dance
		return AlParty.skill_dictionary[["kick", "gale_dance"].pick_random()]
		

@warning_ignore("shadowed_global_identifier")
func z_pan_end(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if round % 2 == 1:
		# on odd rounds, use Panic Song
		return AlParty.skill_dictionary["panic_pipes"]
	else:
		# on odd rounds, use Rage Song
		return AlParty.skill_dictionary["passion_pipes"]

func z_satyr(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# on even-numbered (fear) turns:
	if round % 2 == 0:
		# if right satyr and Pan is debuffed, 33% chance to use Debaneall:
		if u.place % 2 == 0 && randf() < 0.33 && allies[0].get_debuff_count() > 1:
			return AlParty.skill_dictionary["debaneall"]
		# if left satyr and Pan is afflicted, 33% chance to use Deblightall:
		if u.place % 2 == 0 && randf() < 0.33 && allies[0].get_ailment_count() > 1:
			return AlParty.skill_dictionary["deblightall"]
		# use Swagger, Swig, or Wild Dance
		return AlParty.skill_dictionary[["swagger", "swig", "wild_dance"].pick_random()]
	
	# on odd-numbered (rage) turns:
	else:
		# if any living women are present, 25% chance to use Leer:
		if randf() < 0.25 && _get_living_members(_get_gender_members(enemies, HeroData.Genders.FEMALE)).size() != 0:
			targeting_algorithm = "target_female_enemy"
			return AlParty.skill_dictionary["leer"]
		if randf() < 0.10 && _get_living_members(_get_gender_members(enemies, HeroData.Genders.MALE)).size() != 0:
			targeting_algorithm = "target_male_enemy"
			return AlParty.skill_dictionary["glower"]
		
		return AlParty.skill_dictionary["kick"]

@warning_ignore("shadowed_global_identifier")
func z_peluda(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if !flag_a && u.hp < u.max_hp * 0.5:
		flag_b = true
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["great_flood"]
	elif flag_a && flag_b:
		flag_b = false
		return AlParty.skill_dictionary[["sting", "maul"].pick_random()]
	if flag_a:
		use_alt_skill_list = true
	return random(u, allies, enemies, round)
	
@warning_ignore("shadowed_global_identifier")
func z_ogre(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:

	if u.is_hp_under_f(0.25) && !flag_a:
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["devour"]
	
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_spider(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if no enemies 
	if allies[1].is_dead:
		use_alt_skill_list = true
		return random(u, allies, enemies, round)
	
	# otherwise, use regular script
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_spider_trapdoor(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	var slowed_enemy_count := 0
	
	for hero in enemies:
		if hero.has_state("slow"):
			slowed_enemy_count += 1
	
	# If at least two living enemies haven't been slowed, use Wide Web
	if slowed_enemy_count < _get_living_members(enemies).size() - 2:
		return AlParty.skill_dictionary["wide_web"]
	else:
		return AlParty.skill_dictionary["attack"]

@warning_ignore("shadowed_global_identifier")
func z_spider_nest(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if u.hp > u.max_hp * 0.5:
		return [AlParty.skill_dictionary["disgorge_recluse"], AlParty.skill_dictionary["disgorge_trapdoor"], AlParty.skill_dictionary["disgorge_water"], AlParty.skill_dictionary["disgorge_widow"]].pick_random()
	else:
		return random(u, allies, enemies, round)
		
@warning_ignore("shadowed_global_identifier")
func z_spider_nest_death(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	return AlParty.skill_dictionary["disgorge_all"]

@warning_ignore("shadowed_global_identifier")
func z_steel_nightmare(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if first turn or just stalled:
	if round == 1 || flag_b:
		flag_a = false
		flag_c = true
		set_on_action_executed("flag_b", false)
		# Start engine
		return AlParty.skill_dictionary["ignition"]
	
	# if in Fifth Gear, crash and set flag
	if u.has_state("gear_5"):
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["crash"]
	
	# if just crashed, stall and set flag
	if flag_a:
		set_on_action_executed("flag_b", true)
		return AlParty.skill_dictionary["stall"]
	
	flag_c = false
	# otherwise, use a random skill
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_steel_nightmare_end(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if outsped AND NOT CRASHED/STALLING/STARTING UP, use upshift
	
	if flag_c && u.has_state("gear_1"):
		flag_c = false
		return null
	
	if BattleTracker.action_order[0] != u && u.has_state("gear_1") || u.has_state("gear_2") || u.has_state("gear_3") || u.has_state("gear_4"):
		return AlParty.skill_dictionary["upshift"]
	
	# otherwise, do nothing
	return null


@warning_ignore("shadowed_global_identifier")
func z_unicorn(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	counter_a += 1
	if counter_a >= 3 && randf() > 0.03 + (0.1 * float(counter_a)):
		set_on_action_executed("counter_a", 0)
		return AlParty.skill_dictionary["artemis_rain"]
	else:
		return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_unicorn_end(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if u.get_negative_state_count() >= 2 && randf() > 0.5:
		return AlParty.skill_dictionary["purify"]
	else:
		return null

@warning_ignore("shadowed_global_identifier")
func z_waste_worm(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	if flag_a && u.has_state("submerged"):
		flag_a = false
		return AlParty.skill_dictionary["earthquake"]
	elif u.has_state("submerged"):
		flag_a = true
		return AlParty.skill_dictionary["tremor"]
	elif counter_a >= 5 && randf() < 0.66:
		set_on_action_executed("counter_a", 0)
		return AlParty.skill_dictionary["submerge"]
	elif counter_b >= 5 && randf() < 0.5:
		set_on_action_executed("counter_b", 0)
		return AlParty.skill_dictionary["swallow"]
	else:
		flag_a = false
		counter_a += 1
		counter_b += 1
		return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_witch_crone(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if any ally is Prepared, use Concentrate
	if _get_members_with_state(allies, "preparing").size() == 1:
		return AlParty.skill_dictionary["concentrate"]
	
	# if turn + 1 is a multiple of 3, all three witches can act, and global ai seed > 2/3, use Prepare	
	if (round + 1) % 3 == 0 && _get_actionable_members(allies).size() == 3 && Rng.global_rn > 0.667:
		return AlParty.skill_dictionary["prepare"]
	
	
	# if at least one ally has lost at least 300 health, 33% chance to use Medicine on lowest-HP ally
	var lowest_hp_ally = sort_by_lowest_hp(allies)[0]
	
	if lowest_hp_ally.hp + 300 <= lowest_hp_ally.max_hp && randf() < 0.33:
		advance_set_target(lowest_hp_ally)
		return AlParty.skill_dictionary["medicine"]
	
	# otherwise, use Tox or Frost
	return random(u, allies, enemies, round)
	

@warning_ignore("shadowed_global_identifier")
func z_witch_crone_end(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if Prepared, all three witches Concentrated, and all three witches can act, use Tri-Frost
	if !u.has_state("preparing"):
		return null
	for ally in allies:
		if !ally.has_state("concentrating") || !ally.can_act():
			return null
	
	return AlParty.skill_dictionary["tri_frost"]

@warning_ignore("shadowed_global_identifier")
func z_witch_maiden(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if any ally is Prepared, use Concentrate
	if _get_members_with_state(allies, "preparing").size() == 1:
		return AlParty.skill_dictionary["concentrate"]
	
	print("ROUND: %s" % str((round + 1) % 3))
	
	if (round + 1) % 3 == 0 && _get_actionable_members(allies).size() == 3 && Rng.global_rn < 0.333:
		return AlParty.skill_dictionary["prepare"]
	
	# otherwise, use Tempt, Hex, or Thunder
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_witch_maiden_end(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if Prepared, all three witches Concentrated, and all three witches can act, use Tri-Thunder
	if !u.has_state("preparing"):
		return null
	for ally in allies:
		if !ally.has_state("concentrating") || !ally.can_act():
			return null
	
	return AlParty.skill_dictionary["tri_thunder"]
	
	# otherwise, do nothing
	return null

@warning_ignore("shadowed_global_identifier")
func z_witch_mother(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if any ally is Prepared, use Concentrate
	if _get_members_with_state(allies, "preparing").size() == 1:
		return AlParty.skill_dictionary["concentrate"]
	
	# if turn + 1 is a multiple of 3, all three witches can act, and 1/3 < global ai seed < 2/3, use Prepare	
	if (round + 1) % 3 == 0 && _get_actionable_members(allies).size() == 3 && Rng.global_rn < 0.667 && Rng.global_rn > 0.333:
		return AlParty.skill_dictionary["prepare"]
	
	# if lowest-HP ally doesn't have P.DEF+, 50% chance to cast Full Ward
	var lowest_hp_ally = sort_by_lowest_hp(allies)[0]
	var highest_hp_ally = sort_by_lowest_hp(allies)[-0]
	
	if !lowest_hp_ally.has_state("pdef_up") && randf() < 0.5:
		advance_set_target(lowest_hp_ally)
		return AlParty.skill_dictionary["harmward"]
	
	# if highest-HP ally doesn't have M.ATK+, 50% chance to cast Mindhone
	if !highest_hp_ally.has_state("matk_up") && randf() < 0.5:
		advance_set_target(highest_hp_ally)
		return AlParty.skill_dictionary["mindhone"]
	
	# otherwise, cast Blaze
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_witch_mother_end(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if Prepared, all three witches Concentrated, and all three witches can act, use Tri-Blaze
	if !u.has_state("preparing"):
		return null
	for ally in allies:
		if !ally.has_state("concentrating") || !ally.can_act():
			return null
	
	return AlParty.skill_dictionary["tri_blaze"]
	
	# otherwise, do nothing
	return null

@warning_ignore("shadowed_global_identifier")
func z_wizened_thing(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	return random(u, allies, enemies, round)

@warning_ignore("shadowed_global_identifier")
func z_wyrmling(u : Combatant, allies : Array[EnemyCombatant], enemies : Array[HeroCombatant], round : int) -> SkillData:
	# if HP < 50% and Liftoff hasn't been used yet
	if !flag_a && u.is_hp_under_f(0.5):
		set_on_action_executed("flag_a", true)
		return AlParty.skill_dictionary["liftoff"]
	else:
		return random(u, allies, enemies, round)
