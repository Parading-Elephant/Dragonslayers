extends Control
class_name BattleScreen

signal unavailable_option_selected
signal available_option_selected
signal menu_shift
signal menu_cancel
signal skill_complete
signal effect_complete
signal on_enemy_defeat(index : int)
signal battle_over(outcome : BattleOutcomes)
signal animation_complete

enum Menus {NONE = -1, COMMAND = 0, SKILL = 1, ITEM = 2, ENEMY = 3, ALLY = 4}
enum BattleOutcomes {VICTORY = 0, ESCAPE = 1, DEFEAT = 2, NON_GAME_OVER_DEFEAT = 3}
enum CostTypes {MP = 0, HP = 1, FREE = 2}
enum DamageTypes {NONE = 0, PHYSICAL = 1, MAGICAL = 2}
enum TargetingTypes {ENEMY_ONE = 0, ENEMY_ALL = 1, ENEMY_RANDOM = 2, ALLY_ONE = 3, ALLY_ALL = 4, ALLY_RANDOM = 5, SELF = 6, DEAD_ALLY = 7}
enum Sides {HEROES = 0, ENEMIES = 1}

@onready var Global = get_node("/root/AlParty")
@onready var enemy_sprites = %EnemySprites
@onready var enemy_panels = %EnemyPanels

@onready var command_menu = $MenuContainer/CommandMenu

@onready var skill_menu_template = $MenuTemplates/SkillMenuTemplate
@onready var item_menu_template = $MenuTemplates/ItemMenuTemplate
@onready var enemy_menu_template = $MenuTemplates/EnemyMenuTemplate	

var Alphabet = ["A", "B", "C", "D"]

const CUSTOM_LIST_MENU = preload("res://custom_list_menu.tscn")
const CUSTOM_LIST_MENU_BUTTON = preload("res://scenes/ui_components/custom_list_menu_button.tscn")

var basic_defend : SkillData = preload("res://data/skills/defend.tres")
var basic_escape : SkillData = preload("res://data/skills/escape.tres")

var cursor_memory_main : Array[int] = [0, 0, 0, 0]
var cursor_memory_skill : Array[int] = [0, 0, 0, 0]

var RNG = RandomNumberGenerator.new()
@export var damage_variance_low_bound := 0.95
@export var damage_variance_high_bound := 1.05
@export var extreme_damage_variance_low_bound := 0.01
@export var extreme_damage_variance_high_bound := 2.55
@export var allow_fleeing := true
@export var start_of_round_wait := 0.25 #sec
@export var end_of_round_wait := 0.25 #sec

var formation_data : FormationData
var party_data : PartyData = preload("res://data/party.tres")
var party_size : int

var floating_text = preload("res://floating_text.tscn")
var enemy_sprite_template = preload("res://enemy_sprite.tscn")
var enemy_panel_template = preload("res://enemy_panel.tscn")
#var skill_button = preload("res://skill_button.tscn")

var herodata1 : HeroData
var hero1 : HeroCombatant
var active_hero_index : int
var heroes : Array[HeroCombatant] = []

# heroes currently capable of acting
var actionable_heroes: Array[HeroCombatant]

#var enemydata1 : EnemyData
#var enemy1 : EnemyCombatant
var enemies : Array[EnemyCombatant]

var current_round := 1

var selected_skill : SkillData
var using_item : bool
var item_to_use : ItemData
var player_intents : Array[Intent]
var all_intents : Array[Intent]
var triggered_skill_queue : Array[Intent] = []

var battle_outcome := BattleOutcomes.VICTORY
var escaped := false

var last_menu : Menus

const pc_damage_popup_pos : Array[Vector2i] = [Vector2i(120, 536), Vector2i(307, 536), Vector2i(499, 536), Vector2i(689, 536)]
var enemy_damage_popup_pos : Array[Vector2]
var enemy_sprite_positions : Array[Vector2]

var enemy_place_to_sprite_place : Dictionary = {}
var free_enemy_sprite_positions : Array[bool]

var last_effect_damage := 0

var wait_for_anim := false
var anim_playing : bool = false

#var action_order : Array[Combatant] = []

# Called when the node enters the scene tree for the first time.
func _ready():
	formation_data = AlParty.encounter_formation

	menu_shift.connect(Sfx._on_menu_shift)
	
	battle_over.connect(AlParty.on_battle_end)
	
	Rng.change_rn()
	
	#add_child(Transition)
	%Background.texture = AlParty.lair_to_load.background
	
	# check for music override
	if formation_data.music_override:
		# confirm song id is valid
		if Bgm.has(formation_data.music_override):
			# if so, play theme
			Bgm.change_theme(formation_data.music_override)
		else:
			# if not, print error and play default theme
			printerr("Error trying to set battle theme: song id '%s' not found in Bgm._dict's keys" % formation_data.music_override)
			Bgm.change_theme("battle_lair") # should probably make this a constant
	else:
		# if no (valid) music override, play default battle theme
		# in next game, assign theme based on area?
		Bgm.change_theme("battle_lair")
	Transition.fade_into_scene()
	
	#herodata1 = load("res://data/heroes/Ragnar.tres")
	#hero1 = HeroCombatant.new(herodata1)
	
	party_data = Global.party_data
	
	party_size = party_data.heroes.size()
		
	enemy_sprite_positions = formation_data.enemy_sprite_positions
	for i in enemy_sprite_positions.size():
		free_enemy_sprite_positions.append(true)
	
	enemy_damage_popup_pos = enemy_sprite_positions
	
	#build enemy formation
	for i in formation_data.enemies.size():
		var e = EnemyCombatant.new(formation_data.enemies[i], i)
		add_enemy(e)
		print("Adding %s..." % e.c_name)
	
	# disambiguate enemy names
	for enemy in enemies:
		var enemies_of_type_count := 1
		var enemies_of_type_list : Array[EnemyCombatant] = [enemy]
		
		for other_enemy in enemies:
			if(enemy != other_enemy && enemy.c_name == other_enemy.c_name):
				enemies_of_type_count += 1
				enemies_of_type_list.append(other_enemy)
		
		if (enemies_of_type_count > 1):
			for i in enemies_of_type_list.size():
				enemies_of_type_list[i].c_name = "%s %s" % [enemies_of_type_list[i].c_name, Alphabet[i]]
	
	# display enemy sprites and panels
#	for i in enemies.size():
#		%EnemySprites.get_child(i).texture = enemies[i].sprite
#		%EnemySprites.get_child(i).show()
#
#		%EnemyPanels.get_child(i).show()
		
	for i in party_data.heroes.size():
		var h = HeroCombatant.new(party_data.heroes[i], i)
		heroes.append(h)
		add_child(h)
		print("Adding %s..." % h.c_name)
		
	for i in heroes.size():
		%PartyPanels.get_child(i).show()
	
	_update_panels()
	
	#var damage_popup = floating_text.instantiate()
	#damage_popup.Value = 300
	#damage_popup.position = Vector2i(315, 220)
	#add_child(damage_popup)
	
	#_open_main_command_menu()
	
	#enemies[0].c_name = "Evil Eye A"
	#enemies[1].c_name = "Slime A"
	#enemies[2].c_name = "Slime B"
	#enemies[3].c_name = "Evil Eye B"
	
	BattleTracker.heroes = heroes
	BattleTracker.enemies = enemies
	
	# set active hero to first actionable hero and open command window
	for h in heroes:
		print(h.c_name)
		if (h.can_act()):
			print("%s can act; adding to actionable heroes." % h.c_name)
			actionable_heroes.append(h)
			#break #omfg
	
	active_hero_index = 0
	%PartyPanels.get_child(actionable_heroes[active_hero_index].place).on_action_begin()
	
	# TODO: skip input phase if no hero is actionable
	
	_update_panels()
	
	_open_main_command_menu()
	
	
	#_process_skill(enemy1, hero1, enemy1.basic_attack)
	
	#_process_round([Intent.new(hero1, enemy1, hero1.basic_attack), Intent.new(enemy1, hero1, enemy1.basic_attack)])

func _get_active_hero() -> HeroCombatant:
	return actionable_heroes[active_hero_index]

func _living_heroes() -> Array[HeroCombatant]:
	var hs : Array[HeroCombatant] = []
	
	for h in heroes:
		if !h.is_dead:
			hs.append(h)
	
	return hs

func _dead_heroes() -> Array[HeroCombatant]:
	var hs : Array[HeroCombatant] = []
	
	for h in heroes:
		if h.is_dead:
			hs.append(h)
	
	return hs

func _dead_enemies() -> Array[EnemyCombatant]:
	var es : Array[EnemyCombatant] = []
	
	for e in enemies:
		if e.is_dead:
			es.append(e)
	
	return es

func _get_heroes(include_living : bool, include_dead : bool):
	var hs : Array[HeroCombatant] = []
	
	for h in heroes:
		if (h.is_dead == include_dead || !h.is_dead == include_living):
			hs.append(h)
	
	return hs

func _living_enemies() -> Array[EnemyCombatant]:
	var es : Array[EnemyCombatant] = []
	
	for e in enemies:
		if !e.is_dead:
			es.append(e)
	
	return es

func _get_random_hero(living_only : bool):
	var hs
	
	if(living_only):
		hs = _living_heroes()
	else:
		hs = heroes
	
	var selection = hs[RNG.randi_range(0, hs.size() - 1)]
	return selection
	
func _get_random_enemy(living_only : bool):
	var es
	
	if(living_only):
		es = _living_enemies()
	else:
		es = enemies
	
	var selection = es[RNG.randi_range(0, es.size() - 1)]
	return selection
	
func _get_first_living_enemy() -> EnemyCombatant:
	return _living_enemies()[0]

func _get_first_living_hero() -> HeroCombatant:
	return _living_heroes()[0]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func _open_main_command_menu():
	#if active_hero_index == 0:
		#%CommandMenu.close_on_ui_cancel = false
	#else:
		#%CommandMenu.close_on_ui_cancel = true
	#
	## set selected command to last-used command, or Attack if first turn
	#%CommandMenu.select(cursor_memory_main[_get_active_hero().place])
	#
	## show menu
	#%CommandMenu.show()
	#
	## give menu focus
	#%CommandMenu.grab_focus()
	#
	## display active hero's name
	#%MessagePane/Text.set_text(_get_active_hero().c_name)
	
	# show menu
	command_menu.show()
	
	# give menu focus
	command_menu.assume_focus_memory(cursor_memory_main[_get_active_hero().place])
	
	# display active hero's name
	%MessagePane/Text.set_text(_get_active_hero().c_name)

func _close_main_command_menu():
	# hide menu
	command_menu.hide()

func _open_skill_menu(h : HeroCombatant):
	#print("_open_skill_menu: opening %s's skill menu" % _get_active_hero().c_name)
	#
	## build menu
	#%SkillMenu.clear()
	#
	#for i in h.skills.size():
		#var s = h.skills[i]
		#
		#print("#%s: Adding %s to skill menu" % [i, s.c_name])
		#var selectable : bool
		#
		## make skill selectable if costless or cost payable
		#selectable = ((s.cost_type == CostTypes.FREE) || (s.cost_type == 0 && s.cost_value <= h.mp) || (s.cost_type == 1 && s.cost_value <= h.hp)) 
		#
		## add skill to menu
		#%SkillMenu.add_item(s.c_name, s.icon)
		#
		## if skill is unselectable, change its background color
		#if(!selectable):
			#print("%s unselectable" % s.c_name)
			#%SkillMenu.set_item_custom_bg_color(%SkillMenu.get_item_at_position(Vector2i(0, %SkillMenu.get_item_count()), true), Color(0.545098, 0, 0, 0.5))
		#
		#var cost_label = %SkillMPCosts.get_child(i)
		## if skill has a cost, add it (in orange if it costs HP)
		#if s.cost_type != CostTypes.FREE:
			#print("Cost: %s" % s.cost_value)
			#
			#cost_label.text = "%s" % s.cost_value
			#if s.cost_type == CostTypes.HP:
				#cost_label.self_modulate = Color.ORANGE
			#else:
				#cost_label.self_modulate = Color.WHITE
			#cost_label.show()
		#else:
			#print("Cost: free")
			#cost_label.text = " "
			#cost_label.show()
	#
	#
	## give last-selected option focus
	#%SkillMenu.select(cursor_memory_skill[_get_active_hero().place])
	#
	## show menu
	#%SkillMenu.show()
	#
	## give menu focus
	#%SkillMenu.grab_focus()
	
	var menu := skill_menu_template.duplicate()
	%MenuContainer.add_child(menu)
	menu.build_skill_menu_from_combatant(h)
	menu.show()
	menu.assume_focus_memory(cursor_memory_skill[_get_active_hero().place])
	
	# show description panel
	%DescriptionPanel.show()
	
	# set description panel's text to first skill's description
	#%DescriptionText.text = _get_active_hero().skills[0].description
	
	return

func _close_skill_menu():
	## hide menu
	#%SkillMenu.hide()
	#
	## empty menu's contents
	#%SkillMenu.clear()
	#
	## hide cost labels
	#for lbl in %SkillMPCosts.get_children():
		#lbl.hide()
	
	# delete skill menu
	# get skill menu
	var skill_menu = %MenuContainer.get_child(-1)
	%MenuContainer.remove_child(skill_menu)
	
	skill_menu.queue_free()
	
	# hide description panel
	%DescriptionPanel.hide()

func _open_item_menu():
	#%ItemMenu.clear()
	#
	#for item in AlParty.inventory:
		#var selectable = item.usable_in_battle
		#
		#%ItemMenu.add_item(item.c_name, item.icon)
	#
		#if(!selectable):
			#print("%s unselectable" % item.c_name)
			#%ItemMenu.set_item_custom_bg_color(%ItemMenu.get_item_at_position(Vector2i(0, %ItemMenu.get_item_count()), true), Color(0.545098, 0, 0, 0.5))
	#
	#%ItemMenu.select(0)
	#
	#%ItemMenu.show()
	#%ItemMenu.grab_focus()
	
	var menu = item_menu_template.duplicate()
	%MenuContainer.add_child(menu)
	menu.build_item_use_menu(AlParty.inventory)
	menu.assume_focus_memory(0)
	
	
	%DescriptionPanel.show()
	#%DescriptionText.text = AlParty.inventory[0].description
	
	return
	
	
func _close_item_menu():
	var item_menu = %MenuContainer.get_child(-1)
	%MenuContainer.remove_child(item_menu)
	item_menu.hide()
	item_menu.queue_free()
	# hide description panel
	%DescriptionPanel.hide()

func _open_enemy_menu(l_m : Menus, t_t : SkillData.TargetingTypes):
	last_menu = l_m
	print("_open_enemy_menu: opening enemy menu")
	
	var em = enemy_menu_template.duplicate()
	%MenuContainer.add_child(em)
		
	# build menu
	#em.clear()
	#em.reset()
	#
	# for AoE skills, just print "ALL ENEMIES"
	if(t_t == TargetingTypes.ENEMY_ALL):
		em.targeted_side = em.Sides.MONSTERS
		
		em.add_option_from_string("All Enemies")
		em.corresponding_indices.append(0)
	
	elif(t_t == TargetingTypes.ENEMY_ONE):
		em.targeted_side = em.Sides.MONSTERS
		
		for i in enemies.size():
			if(enemies[i].is_dead):
				print("%s is dead; skipping" % enemies[i].c_name)
				continue
			
			print("Adding %s to enemy menu" % enemies[i].c_name)
			em.add_option_from_string(enemies[i].c_name)
			em.corresponding_indices.append(i)
	
	elif(t_t == TargetingTypes.ENEMY_RANDOM):
		em.targeted_side = em.Sides.MONSTERS
		
		em.add_option_from_string("Random Enemy")
		em.targeted_side = em.Sides.MONSTERS
		em.corresponding_indices.append(0)
	
	# for AoE skills, just print "ALL ALLIES"
	elif(t_t == TargetingTypes.ALLY_ALL):
		em.targeted_side = em.Sides.HEROES
		
		em.add_option_from_string("All Allies")
		em.corresponding_indices.append(0)
		
	elif(t_t == TargetingTypes.ALLY_ONE):
		em.targeted_side = em.Sides.HEROES
		
		for i in heroes.size():
			# TODO: check if skill targets dead allies
			if(heroes[i].is_dead):
				print("%s is dead; skipping" % heroes[i].c_name)
				continue
			
			print("Adding %s to ally menu" % heroes[i].c_name)
			em.add_option_from_string(heroes[i].c_name)
			em.corresponding_indices.append(i)
	
	elif(t_t == TargetingTypes.SELF):
		em.targeted_side = em.Sides.HEROES
		
		em.add_option_from_string("Self")
		em.corresponding_indices.append(_get_active_hero().place)
	
	elif(t_t == TargetingTypes.DEAD_ALLY):
		em.targeted_side = em.Sides.HEROES
		
		for i in heroes.size():
			if heroes[i].is_dead:
				em.add_option_from_string(heroes[i].c_name)
				em.corresponding_indices.append(i)
		
		if(em.get_option_count() == 0):
			em.add_option_from_string("No Targets", null, false)
		
	em.initialize()
	em.assume_focus_memory(0)
	em.show()

func _close_enemy_menu():
	# hide menu
	#%EnemyMenu.hide()
	var menu = %MenuContainer.get_child(-1)
	
	%MenuContainer.remove_child(menu)
	menu.queue_free()
	
	# empty menu
	%EnemyMenu.clear()

func _get_enemy_intents():
	
	for e in enemies:
		if(e.can_act()):
			var intent : Intent
			@warning_ignore("unused_variable")
			var skill : SkillData = null
			@warning_ignore("unused_variable")
			var target : Combatant = null
			
			#if e.uses_new_ai_script:
			intent = e.ai_script.get_intent(e, enemies, heroes, current_round)
			#else:
#				if (skill != null):
#					print("oops")
#
#				if e.revenge_skill && _get_dead_enemy_count() == 1 && !e.revenge_skill_used:
#					skill = e.revenge_skill
#					e.revenge_skill_used = true
#
#				# if HP has fallen low enough to use a threshold skill and that skill hasn't been used yet, pick it
#				# note: currently, just SELECTING the skill adds it to the list of used skills; that's probably undesirtable
#				# TODO: add is_threshold_skill and threshold_skill_index to Intent, set threshold_skill_used during process_skill()
#				if skill == null:
#					for i in e.threshold_skills.size():
#						if e.hp <= e.max_hp * e.threshold_skills.keys()[i] && !e.threshold_skill_used[i]:
#							skill = e.threshold_skills.values()[i]
#							e.threshold_skill_used[i] = true
#							break
#
#				# otherwise, pick random skill
#				if skill == null:
#					# pick (index of) random skill
#					var sk_index := RNG.randi_range(0, e.skills.size() - 1)
#					print("%s selected %s" % [e.c_name, e.skills[sk_index].c_name])
#
#					# 50% chance to reroll if the same skill was used last round
#					if sk_index == e.skill_picked_last_round:
#						print("Same skill was used last round")
#						if(RNG.randi_range(0, 5) != 5):
#							print("Reroll check passed; rerolling")
#							sk_index = RNG.randi_range(0, e.skills.size() - 1)
#							print("%s selected %s" % [e.c_name, e.skills[sk_index].c_name])
#						print("Reroll check failed")
#
#					skill = e.skills[sk_index]
#					e.skill_picked_last_round = sk_index
#
#				# target
#				if(skill.targeting_type == skill.TargetingTypes.ALLY_ONE || skill.targeting_type == skill.TargetingTypes.ALLY_ALL || skill.targeting_type == skill.TargetingTypes.ALLY_RANDOM || skill.targeting_type == skill.TargetingTypes.SELF):
#					target = _get_random_enemy(true)
#				else:
#					target = _get_random_hero(true)
#
#				intent = Intent.new(e, target, skill)
			
			if intent.skill.id == "pass":
				print("%s passes" % e.c_name)
				continue
			print("Adding: %s" % intent.as_string())	
			all_intents.append(intent)
	
	for h in actionable_heroes:
		var intent = h.intent
		print("Adding: %s" % intent.to_string())
		all_intents.append(intent)
	
	# other intent list-building stuff goes here for now
	#all_intents.append_array(player_intents)
	#player_intents.clear()
	#all_intents.append_array(player_intents)
	
	_process_round(all_intents)

func _process_round(intents : Array[Intent]):
	var end_of_round_actions : Array[Intent] = []
	# reset action order tracker
	BattleTracker.action_order = []
	
	await get_tree().create_timer(start_of_round_wait).timeout
	intents.sort_custom(_intent_comparison)
	
	await process_intent_group(intents)
	
	# end-of-round actions
	for enemy in enemies:
		if !enemy.is_dead && enemy.ai_script.extra_action_at_round_end:
			var enemy_action := enemy.ai_script.get_intent(enemy, enemies, heroes, current_round, AIScript.ActionTypes.END)
			if enemy_action != null:
				end_of_round_actions.append(enemy_action)
	
	if end_of_round_actions.size() != 0:
		await process_intent_group(end_of_round_actions)
	
	player_intents.clear()
	_round_cleanup()

func process_intent_group(intents : Array[Intent]):
	for intent in intents:
		var u = intent.user
		var t = intent.target
		var s = intent.skill
		var t_side
		#var action_failed : bool = false
		var action_failure_string : String = ""
		
		if t is HeroCombatant:
			t_side = Sides.HEROES
		if t is EnemyCombatant:
			t_side = Sides.ENEMIES
		
		# if battle is over AND INTENT DOESN'T IGNORE DEATH, end round immediately
		if(false && !intent.ignores_death):
			_round_cleanup(true)
			
			print("This text shouldn't appear! (_process_round)")
			return
		
		# if user can't act, skip intent
		if(!u.can_act() && !s.ignores_cant_act && !intent.ignores_death):
			print("User %s can't act! Skipping..." % u.c_name)
			continue
			
		# if target is dead and skill can't target dead, retarget
		# breaks if no valid target exists but battle isn't over (this shouldn't happen,
		# but it *DOES* constitute an engine limitation)
		if(t.is_dead && !s.can_target_dead):
			print("Target %s is dead! Retargeting..." % t.c_name)
			var original_intent = intent
			var new_intent : Intent
			
			# Create new intent target
			# If target was a hero, target a random living hero
			if(t_side == Sides.HEROES):
				new_intent = Intent.new(original_intent.user, _get_first_living_hero(), original_intent.skill)
			
			# If target was an enemy, target the first (leftmost) living enemy
			elif(t_side == Sides.ENEMIES):
				new_intent = Intent.new(original_intent.user, _get_first_living_enemy(), original_intent.skill)
			
			# Overwrite old intent and associated variables
			intent = new_intent
			u = intent.user
			t = intent.target
			s = intent.skill
			print("Selected %s for new target" % t.c_name)
		
		# if user doesn't have enough HP/MP to pay for skill, skip intent
		if((s.cost_type == CostTypes.MP && u.mp < s.cost_value) || 
				(s.cost_type == CostTypes.HP && u.hp <= s.cost_value)) && u is HeroCombatant:
			continue

		# if user is afraid/enraged/embargoed/silenced and the skill violates that, skip intent
		if s.targets_enemy() && u.is_afraid() && !s.ignores_cant_act && !intent.ignores_death:
			action_failure_string = "%s shivers!" % u.c_name
			_play_effect_animation(u, "failure_fear")
			
		if s.targets_ally() && u.is_enraged() && !s.ignores_cant_act && !intent.ignores_death:
			action_failure_string = "%s seethes!" % u.c_name
			_play_effect_animation(u, "failure_rage")
			
		if intent.consumes_item && u.is_embargoed() && !s.ignores_cant_act && !intent.ignores_death:
			action_failure_string = "%s fumbles the item!" % u.c_name
			_play_effect_animation(u, "failure_fear")
			
		if (!s.is_basic_attack) && u.is_silenced() && !s.ignores_cant_act && !intent.ignores_death:
			action_failure_string = "%s can't remember how to do that..." % u.c_name
			_play_effect_animation(u, "failure_fear")
		
		if action_failure_string != "":
			%MessagePane/Text.set_text(action_failure_string)
			await get_tree().create_timer(1.4).timeout
			continue
		
		# otherwise, execute intent
		await _process_skill(u, t, s)
		
		if intent.consumes_item:
			print("Consumed %s" % intent.item_to_consume.c_name)
			AlParty.inventory.erase(intent.item_to_consume)
		
		if u is EnemyCombatant && intent.var_name != "":
			u.ai_script.set(intent.var_name, intent.var_value)
		
		
		# process triggered effects
		if !triggered_skill_queue.is_empty():
			process_triggered_skill_queue()
		
		# check if battle is over and end round immediately if so?
		if(_battle_over_check()):
			_round_cleanup(true)
			return
	
	# call round cleanup function to handle damage, status decrementation, etc.?

func _intent_comparison(a : Intent, b : Intent):
	if(a.priority == b.priority):
		if(a.spd == b.spd):
			return true
		return a.spd > b.spd
	return a.priority > b.priority

#func _check_intent_validity(intent : Intent):
#	if(intent.target.is_dead): 
#		return false
	

func _process_skill(u : Combatant, t : Combatant, s : SkillData) -> bool:
	print("Processing: %s: %s -> %s" % [u.c_name, s.c_name, t.c_name])
	# This function will only be called if the target is alive, so we can skip that check 
	# Ditto for checking the user's HP/MP
	
	var last_effect_hit := true
	var combatants_hit_by_last_effect : Array[Combatant] = []
	
	BattleTracker.action_order.append(u)
	
	# Deduct skill's cost from user's HP or MP
	if u is HeroCombatant:
		if(s.cost_type == CostTypes.MP):
			if(s.cost_value > u.mp):
				print("%s doesn't have enough MP to use %s!" % [u.c_name, s.c_name])
				emit_signal("skill_complete")
				return false
			else:
				u.mp -= s.cost_value
		elif(s.cost_type == CostTypes.HP):
			if(s.cost_value > u.hp):
				print("%s doesn't have enough HP to use %s!" % [u.c_name, s.c_name])
				emit_signal("skill_complete")
				return false
			else:
				u.hp -= s.cost_value
	_update_panels()

	if s.required_state != "":
		if !u.has_state(s.required_state):
			print("%s missing required state for %s: %s" % [u.c_name, s.c_name, s.required_state])
			emit_signal("skill_complete")
			return false
	
	if u is HeroCombatant:
		%PartyPanels.get_child(u.place).on_action_begin()
	
	# Make panel display name and user of skill
	%MessagePane/Text.text = "%s: %s" % [u.c_name, s.c_name]
	
	# if (valid) music override exists, play it
	if s.music_override && Bgm.has(s.music_override):
		Bgm.change_theme(s.music_override)
	
	# If target type is single, set target to intent target
	
	
	# Execute skill on each target
	for i in s.effects.size():
		var effect := s.effects[i]
		# retargeting code goes here?
		
		# if this effect requires the previous effect to have hit and it didn't, skip it
		if s.skips_effects_on_miss && s.skip_effect_n_on_miss[i] && !last_effect_hit:
			continue
		# conditional code (cancel on miss) goes here
		
		# execute effect on target, get list of combatants hit by last effect, and check if list was empty
		combatants_hit_by_last_effect = await _process_effect(u, t, effect, combatants_hit_by_last_effect)
		last_effect_hit = !combatants_hit_by_last_effect.is_empty()
	
	u.has_acted_this_round = true
	
	await get_tree().create_timer(1.0).timeout
	if u is HeroCombatant:
		%PartyPanels.get_child(u.place).on_action_end()
	
	# reset last-effect damage tracker
	last_effect_damage = 0
	
	emit_signal("skill_complete")
	return true

# executes effect on targeted combatants; returns list of combatants hit
func _process_effect(u : Combatant, t : Combatant, e : EffectData, c_h_b_l_e : Array[Combatant]) -> Array[Combatant]:
	anim_playing = false
	
	var combatants_hit : Array[Combatant] = []
	var targets : Array[Combatant] = []
	
	if(e.targeting_type == e.EffectTargetingTypes.ALLY_SELECTED || e.targeting_type == e.EffectTargetingTypes.ENEMY_SELECTED):
		targets.append(t)
	
	# If target type is group, set target to all members of intent target's side
	elif(e.targeting_type == e.EffectTargetingTypes.ALLY_ALL):
		if u is HeroCombatant:
			targets.append_array(_get_heroes(true, e.can_target_dead))
		elif u is EnemyCombatant:
			targets.append_array(_living_enemies())
	
	elif(e.targeting_type == e.EffectTargetingTypes.ENEMY_ALL):
		if u is HeroCombatant: 
			targets.append_array(_living_enemies())
		elif u is EnemyCombatant:
			targets.append_array(_living_heroes())
	
	elif(e.targeting_type == e.EffectTargetingTypes.ENEMY_RANDOM):
		if u is HeroCombatant:
			targets.append(_living_enemies().pick_random())
		if u is EnemyCombatant:
			targets.append(_living_heroes().pick_random())
	
	elif(e.targeting_type == e.EffectTargetingTypes.SELF):
		targets.append(u)
	
	elif(e.targeting_type == e.EffectTargetingTypes.HIT_BY_PREVIOUS):
		targets.append_array(c_h_b_l_e)
	
	for target in targets:
		# skip target if null
		if target == null:
			printerr("Target is null")
			continue
		
		# skip target if the skill is hardcoded to exclude them
		if !e.cant_target_id.is_empty() && e.cant_target_id.has(target.id):
			print("Effect can't target combatant with id: %s" % [target.id])
			continue
		
		# execute effect on target; if it hits, add them to combatants_hit
		if !target.is_dead || e.can_target_dead:
			if await _execute_effect_on_target(u, target, e):
				combatants_hit.append(target)
	
	# remove relevant effects from user
	var states_to_remove : Array[State] = []
	for state in u.States:
		if state.ends_on_action_taken:
			states_to_remove.append(state)
	for state in states_to_remove:
		u.States.erase(state)
	
	if anim_playing:
		await animation_complete
	
	effect_complete.emit()
	return combatants_hit

func _execute_effect_on_target(u : Combatant, t: Combatant, e: EffectData) -> bool:
	var target_hit : bool
	
	if e.required_target_state != "" && !t.has_state(e.required_target_state):
		_update_panels()
		if e.has_animation:
			_play_effect_animation(t, e.animation)
		
		return false
	
	if(e is DamageEffect):
		target_hit = false
		var hit : bool
		
		if(!e.can_miss):
			hit = true
		else:
			var hit_target = e.base_accuracy + u.hit_modifier() - t.eva - t.eva_modifier()
			var hit_roll = RNG.randi_range(1, 100)
			
			hit = (hit_roll <= hit_target)
			
			if hit:
				print("Hit (%s <= %s)" % [hit_roll, hit_target])
			else:
				print("Miss (%s > %s)" % [hit_roll, hit_target])
			
		# Deal damage to target based on skill damage weights, damage multipliers
		if(hit):
			target_hit = true
			
			var final_dmg : int
			var base_dmg : float
			var product_of_damage_multipliers : float
			var random_multiplier : float
			var elemental_multiplier : float
			var phylum_multiplier : float
			var special_multiplier : float = 1.0
			
			if(e.damage_formula == e.Types.STAT):
				# calculate base damage
				base_dmg = (e.user_patk_weight * u.patk_postmod() + e.user_matk_weight * u.matk_postmod()
						- e.target_pdef_weight * t.pdef_postmod() - e.target_mdef_weight * t.mdef_postmod())

				# calculate damage multiplier
				if(e.damage_type == DamageTypes.NONE):
					product_of_damage_multipliers = 1
					print("Damage multiplier = 1")
				elif(e.damage_type == DamageTypes.PHYSICAL):
					product_of_damage_multipliers = u.outgoing_pdmg_multiplier() * t.incoming_pdmg_multiplier()
					print("Damage multiplier = %s * %s = %s" % [u.outgoing_pdmg_multiplier(), t.incoming_pdmg_multiplier(), product_of_damage_multipliers])
				elif(e.damage_type == DamageTypes.MAGICAL):
					product_of_damage_multipliers = u.outgoing_mdmg_multiplier() * t.incoming_mdmg_multiplier()
					print("Damage multiplier = %s * %s = %s" % [u.outgoing_mdmg_multiplier(), t.incoming_mdmg_multiplier(), product_of_damage_multipliers])	
				else:
					print("Error: No damage type")
				
				# Get elemental multiplier
				elemental_multiplier = t.element_damage_multipliers.get_mult(e.element)
				
				# check for states' elemental multipliers
				elemental_multiplier = elemental_multiplier * u.outgoing_elemental_multiplier(e.element) * t.incoming_elemental_multiplier(e.element)
				
				# check for phylumkiller multiplier
				if(e.eff_phylum != 0 && e.eff_phylum == t.phylum):
					print("Phylums match")
					phylum_multiplier = 2.0
				else:
					print("Phylums don't match")
					phylum_multiplier = 1.0
				
				# check for ailment multiplier
				if(e.double_damage_vs_inactionable && !t.can_act()):
					print("Helpless bonus")
					special_multiplier *= 2
				
				# check for ambush multiplier
				if(e.double_damage_vs_hasnt_acted && !t.has_acted_this_round && t.can_act):
					print("Hasn't acted bonus")
					special_multiplier *= 2
				
				# check for lost hp multiplier
				if(e.lost_hp_mult != 0.0):
					print("Lost HP bonus")
					special_multiplier *= 1 + e.lost_hp_mult * (u.max_hp - u.hp) / u.max_hp
				
				# get random multiplier
				if u.high_damage_variance:
					random_multiplier = RNG.randf_range(extreme_damage_variance_low_bound, extreme_damage_variance_high_bound)
				else:
					random_multiplier = RNG.randf_range(damage_variance_low_bound, damage_variance_high_bound)
				print("Random multiplier: %s" % random_multiplier)

				# calculate final damage
				final_dmg = int(base_dmg * product_of_damage_multipliers * random_multiplier * elemental_multiplier * phylum_multiplier * special_multiplier)
				
			elif e.damage_formula == e.Types.PERCENTILE:
				elemental_multiplier = 1
				final_dmg = e.percentile_damage * t.max_hp
			elif e.damage_formula == e.Types.FLAT:
				elemental_multiplier = 1
				final_dmg = e.flat_damage
			elif e.damage_formula == e.Types.LEAVE_INTEGER_REMAINING:
				elemental_multiplier = 1
				final_dmg = t.hp - e.flat_damage
			
			# make sure final damage isn't less than 0
			final_dmg = max(final_dmg, 0)
			
			# cap damage at t.hp if relevant flag set
			if(e.damage_capped_to_hp):
				final_dmg = min(final_dmg, t.hp)

			# print final damage
			print("%s * %s * %s * %s * %s * %s = %s" % [base_dmg, product_of_damage_multipliers, random_multiplier, phylum_multiplier, elemental_multiplier, special_multiplier, final_dmg])
			print(t.hp)
			
			# set last_effect_damage variable to damage
			last_effect_damage += final_dmg
			
			# reduce target's hp by damage
			t.reduce_hp_by_integer(final_dmg)
			
			t.on_receiving_attack_damage(final_dmg)

			# create damage popup
	#		var damage_popup = floating_text.instantiate()
	#		damage_popup.Value = final_dmg
	#
	#		if(t is EnemyCombatant):
	#			damage_popup.position = Vector2i(200 + 160 * t.place, 220)
	#		else:
	#			damage_popup.position = pc_damage_popup_pos[t.place]
	#
	#		add_child(damage_popup)
			if(elemental_multiplier == 0.0 and final_dmg == 0):
				_create_damage_popup("NULL", t, Color.DARK_GRAY)
			elif elemental_multiplier == 1:
				_create_damage_popup("%s" % final_dmg, t, Color.WHITE)
			elif elemental_multiplier > 1:
				_create_damage_popup("%s" % final_dmg, t, Color.WHITE, true, "WEAK", Color.INDIAN_RED)
			elif elemental_multiplier < 1:
				_create_damage_popup("%s" % final_dmg, t, Color.WHITE, true, "RESIST", Color.CADET_BLUE)
			else:
				_create_damage_popup("%s" % final_dmg, t, Color.WHITE)
				

			# kill target and hide sprite if HP = 0
			if(t.death_check()):
				t.is_dead = true
				
			if(t is EnemyCombatant):
				%EnemySprites.get_child(t.place).self_damage()
				if(t.is_dead):
					# play death animation
					kill_enemy(t)
					
			elif(t is HeroCombatant):
				%PartyPanels.get_child(t.place).play_damage_animation()
		
		else:
			# create "MISS" popup
			target_hit = false
			_create_damage_popup("MISS", t, Color.LIGHT_GRAY)
	
	elif(e is HealingEffect):
		target_hit = true
		
		var base_healing : int
		var multiplier : float
		var healing_value : int
		var random_factor : float = randf_range(damage_variance_low_bound, damage_variance_high_bound)
		
		
		if(e.revives_dead):
			t.is_dead = false
		
		if(e.formula_type == e.HealingFormulaTypes.FLAT):
			base_healing = e.flat_healing
		elif(e.formula_type == e.HealingFormulaTypes.PERCENTILE):
			base_healing = int(t.max_hp * e.percentile_healing)
		elif(e.formula_type == e.HealingFormulaTypes.STAT):
			base_healing = int(u.patk_postmod() * u.outgoing_pdmg_multiplier() * e.patk_weight + u.matk_postmod() * e.matk_weight * u.outgoing_mdmg_multiplier() + u.hp * e.current_hp_weight) * random_factor
		elif(e.formula_type == e.HealingFormulaTypes.DRAIN):
			base_healing = last_effect_damage
		
		# apply healing multipliers
		multiplier = 1.0 * u.outgoing_healing_multiplier() * t.incoming_healing_multiplier()
		@warning_ignore("narrowing_conversion")
		healing_value = base_healing * multiplier
		
		# do healing
		t.heal(healing_value)
		
		# create healing popup
		var damage_popup = floating_text.instantiate()
		damage_popup.Value = "%s" % healing_value
		damage_popup.Text_Color = Color.GREEN

		if(t is EnemyCombatant):
			damage_popup.position = enemy_damage_popup_pos[t.place]
		else:
			damage_popup.position = pc_damage_popup_pos[t.place]
				
		add_child(damage_popup)
		
		# make target flash green
		if(t is EnemyCombatant):
			%EnemySprites.get_child(t.place).self_damage()
		elif(t is HeroCombatant):
			%PartyPanels.get_child(t.place).play_healing_animation()
	
	elif(e is StateEffect):
		target_hit = false
		var hit : bool
		var hit_mult = t.ailment_hit_multipliers.get_mult(e.ailment_resistance_type)
		
		# if effect is buff and target is buff-blocked, auto-miss
		if(e.type == e.StateEffectTypes.BUFF && t.is_buff_blocked()):
			print("%s is buff-blocked" % t.c_name)
			hit = false
		# if effect can miss, roll accuracy
		elif(e.can_miss):
			var hit_target : int
			var hit_roll := RNG.randi_range(1, 100)
			
			hit_target = (e.base_accuracy + t.a_eva_modifier()) * hit_mult
			
			hit = (hit_roll <= hit_target)
			if hit:
				print("Hit (%s <= %s)" % [hit_roll, hit_target])
			else:
				print("Miss (%s > %s)" % [hit_roll, hit_target])
		# otherwise, auto-hit
		else:
			hit = true
		
		if(hit):
			# confirm hit
			target_hit = true
			
			# create state object from state resource
			var state_to_add := State.new(e.state)
			
			# set state object's duration and magnitude to those supplied by the effect
			state_to_add.turns_remaining = e.base_turns
			
			if e.magnitude_formula == e.MagnitudeFormulas.NONE:
				# use default magnitude
				pass
			elif e.magnitude_formula == e.MagnitudeFormulas.FLAT:
				state_to_add.magnitude = e.flat_magnitude
			elif e.magnitude_formula == e.MagnitudeFormulas.STAT:
				if u is HeroCombatant:
					state_to_add.magnitude = int(u.matk_postmod() * e.matk_weight * randf_range(damage_variance_low_bound, damage_variance_high_bound))
				elif u is EnemyCombatant:
					# increase if enemy
					state_to_add.magnitude = int(1.25 * u.matk_postmod() * e.matk_weight * randf_range(damage_variance_low_bound, damage_variance_high_bound))
				
			# remove nonstackable states with same ID
			var states_to_remove : Array[State] = []
			
			for state in t.States:
				if state.id == state_to_add.id && !state.stackable:
					states_to_remove.append(state)
					
			for state in states_to_remove:
				t.States.erase(state)
			
			# add state
			t.add_state(state_to_add)
			
			if !e.state.is_hidden || AlParty.show_hidden_status_icons:
				if(t is EnemyCombatant):
					%EnemySprites.get_child(t.place).play_good_effect_animation()
				elif(t is HeroCombatant):
					%PartyPanels.get_child(t.place).play_good_effect_animation()
				
				if e.type != e.StateEffectTypes.AILMENT || !hit_mult || hit_mult == 1.0:
					_create_damage_popup(e.state.c_name.to_upper(), t, Color.REBECCA_PURPLE)
				elif hit_mult >= 1.0:
					_create_damage_popup(e.state.c_name.to_upper(), t, Color.REBECCA_PURPLE, true, "WEAK", Color.INDIAN_RED)
				elif hit_mult <= 1.0:
					_create_damage_popup(e.state.c_name.to_upper(), t, Color.REBECCA_PURPLE, true, "RESIST", Color.CORNFLOWER_BLUE)
		else:
			target_hit = false
			if t.ailment_hit_multipliers.get_mult(e.ailment_resistance_type) == 0.0:
				_create_damage_popup("NULL", t, Color.DARK_GRAY)
			elif e.type == e.StateEffectTypes.BUFF && t.is_buff_blocked():
				_create_damage_popup("BLOCKED", t, Color.DARK_GRAY)
			elif e.type != e.StateEffectTypes.AILMENT || !hit_mult || hit_mult == 1.0:
				_create_damage_popup("MISS", t, Color.WHITE)
			elif hit_mult >= 1.0:
				_create_damage_popup("MISS", t, Color.WHITE, true, "WEAK", Color.INDIAN_RED)
			elif hit_mult <= 1.0:
				_create_damage_popup("MISS", t, Color.WHITE, true, "RESIST", Color.CORNFLOWER_BLUE)
	
	elif(e is EscapeEffect):
		target_hit = false
		var escape_rate : float
		var escape_roll = RNG.randf()
		var escape_successful : bool
		
		var total_enemy_spd := 0
		var speed_ratio : float
		
		if(e.can_fail):
			# get total enemy spd, excluding dead/inactionable enemies
			for enemy in enemies:
				if enemy.can_act():
					total_enemy_spd = enemy.spd
					
			# calculate speed ratio
			@warning_ignore("integer_division")
			speed_ratio = int(u.spd / total_enemy_spd)
			
			# calculate escape rate
			escape_rate = (e.base_success_rate / actionable_heroes.size()) * ((speed_ratio + 1.0) / 2)
			
			print("%s attempts to escape. Rate: %s. Roll: %s." % [u.name, escape_rate, escape_roll])
			escape_successful = escape_roll < escape_rate
		else:
			escape_successful = true
		
		if(!allow_fleeing):
			print("Escape failed (can't flee this fight)")
		if(escape_successful):
			escaped = true
			print("Escape successful")
			pass
		else:
			print("Escape failed (roll > rate)")
			pass
	elif(e is StateRemovalEffect):
		var missed = false
		
		var states_to_remove : Array[State] = []
		
		if e.removes_specific_id == "":
			for state in t.States:
				if((state.type == StateData.Types.BUFF && e.removes_buffs) || (state.type == StateData.Types.DEBUFF && e.removes_debuffs)
					|| (state.type == StateData.Types.AILMENT && e.removes_ailments)) && !state.irremovable:
					if e.can_miss && randi_range(0, 101) > e.accuracy:
						missed = true
					else:
						states_to_remove.append(state)
		else:
			for state in t.States:
				if state.id == e.removes_specific_id && !state.irremovable:
					if e.can_miss && randi_range(0, 101) > e.accuracy:
						missed = true
					else:
						states_to_remove.append(state)
		
		if !states_to_remove.is_empty():
			target_hit = true
		else:
			target_hit = false
		
		for state in states_to_remove:
			print("Erasing %s" % state.c_name)
			t.States.erase(state)
		
		if(!states_to_remove.is_empty()):
			if(t is EnemyCombatant):
				%EnemySprites.get_child(t.place).self_damage()
			elif(t is HeroCombatant):
				%PartyPanels.get_child(t.place).play_healing_animation()
		elif(missed):
			_create_damage_popup("MISS", t, Color.LIGHT_GRAY)
	
	elif(e is MPEffect):
		var mp_restored = e.mp_restored(u, t)
		t.restore_mp(mp_restored)
		_create_damage_popup(str(mp_restored), t, Color.LIGHT_BLUE)
	elif(e is InstantDeathEffect):
		target_hit = false
		var hit : bool
		
		if e.can_miss:
			var hit_target : int
			var hit_roll := RNG.randi_range(1, 100)
			
			hit_target = e.base_accuracy * t.ailment_hit_multipliers.death
			
			hit = (hit_roll <= hit_target)
		
		else:
			hit = true
		
		if hit:
			target_hit = true
			t.hp = 0
			if t.death_check():
				t.is_dead = true
			
			if(t is EnemyCombatant):
				%EnemySprites.get_child(t.place).play_bad_effect_animation()
				kill_enemy(t)
			elif(t is HeroCombatant):
				%PartyPanels.get_child(t.place).play_bad_effect_animation()
			
			_create_damage_popup("DEATH", t, Color.DARK_RED)
		else:
			if t.ailment_hit_multipliers.death == 0.0:
				_create_damage_popup("NULL", t, Color.DARK_GRAY)
			else:
				_create_damage_popup("MISS", t, Color.LIGHT_GRAY)
	elif(e is SummonEffect):
		if !e.req_empty_field || _living_enemies().size() == 0:
			for i in e.summons.size():
				if e.has_hardcoded_sprite_slots():
					add_enemy(EnemyCombatant.new(AlParty.enemy_dictionary[e.summons[i]], 0), true, e.summon_positions[i])
				else:
					add_enemy(EnemyCombatant.new(AlParty.enemy_dictionary[e.summons[i]], 0), true)
		target_hit = true
	elif(e is EmptyEffect):
		target_hit = true
	
	# update panels
	_update_panels()
	if e.has_animation:
		_play_effect_animation(t, e.animation)
	
	return target_hit

func _play_effect_animation(t : Combatant, animation : String):
	var target_sprite
	
	if t is EnemyCombatant:
		target_sprite = %EnemySprites.get_child(t.place)
	
	elif t is HeroCombatant:
		target_sprite = %PartyPanels.get_child(t.place)
	
	if target_sprite:
		anim_playing = true
	
	target_sprite.play_skill_effect_animation(animation)
	await target_sprite.animation_complete
	animation_complete.emit()

# called at end of round; handles status damage, recovery, etc.
func _round_cleanup(battle_is_over: bool = false):
	actionable_heroes.clear()
	player_intents.clear()
	all_intents.clear()
	
	Rng.change_rn()

	# tick down statuses, deal damage, and remove statuses
	for enemy in enemies:
		var already_dead = enemy.is_dead
		var states_to_remove : Array[State] = []
		for state in enemy.States:
			
			state.turns_with_state += 1
			
			if state.flat_damage_at_end_of_turn:
				var dmg = state.magnitude
				enemy.reduce_hp_by_integer(dmg)
				_create_damage_popup("%s" % dmg, enemy)
				if enemy.death_check():
					# TODO: replace with Combatant() function
					enemy.is_dead = true
					free_enemy_sprite_positions[enemy_place_to_sprite_place[enemy.place]] = true
			
			if state.percentile_damage_at_end_of_turn:
				var dmg = int(enemy.max_hp * (float(state.magnitude) / 100))
				enemy.reduce_hp_by_integer(dmg)
				_create_damage_popup("%s" % dmg, enemy)
				if enemy.death_check():
					# TODO: replace with Combatant() function
					enemy.is_dead = true
			
			if state.flat_healing_at_end_of_turn:
				var healing = state.magnitude
				enemy.heal(healing)
				_create_damage_popup("%s" % healing, enemy, Color.GREEN)
			
			if state.percentile_healing_at_end_of_turn:
				var healing = int(enemy.max_hp * (float(state.magnitude) / 100))
				enemy.heal(healing)
				_create_damage_popup("%s" % healing, enemy, Color.GREEN)
			
			if state.skill_triggered_on_turn_end:
				await process_intent_group([Intent.new(enemy, get_appropriate_target(enemy, state.skill_triggered_on_turn_end), state.skill_triggered_on_turn_end)])
			
			if(!state.is_indefinite):
				state.turns_remaining -= 1
				if(state.turns_remaining < 1):
					states_to_remove.append(state)
		if(!states_to_remove.is_empty()):
			for state in states_to_remove:
				enemy.States.erase(state)
				if state.skill_triggered_on_expiry:
					await process_intent_group([Intent.new(enemy, get_appropriate_target(enemy, state.skill_triggered_on_expiry), state.skill_triggered_on_expiry)])
				
		if enemy.is_dead && !already_dead:
			kill_enemy(enemy)
	
	for hero in heroes:
		var states_to_remove : Array[State] = []
		
		for state in hero.States:
			
			state.turns_with_state += 1
			
			if state.flat_damage_at_end_of_turn:
				var dmg = state.magnitude
				hero.reduce_hp_by_integer(dmg)
				_create_damage_popup("%s" % dmg, hero)
				if hero.death_check():
					# TODO: replace with Combatant() function
					hero.is_dead = true
			
			if state.percentile_damage_at_end_of_turn:
				var dmg = int(hero.max_hp * (float(state.magnitude) / 100))
				hero.reduce_hp_by_integer(dmg)
				_create_damage_popup("%s" % dmg, hero)
				if hero.death_check():
					# TODO: replace with Combatant() function
					hero.is_dead = true
			
			if state.flat_healing_at_end_of_turn:
				var healing = state.magnitude
				hero.heal(healing)
				_create_damage_popup("%s" % healing, hero, Color.GREEN)
			
			if state.percentile_healing_at_end_of_turn:
				var healing = int(hero.max_hp * (float(state.magnitude) / 100))
				hero.heal(healing)
				_create_damage_popup("%s" % healing, hero, Color.GREEN)
			
			if state.skill_triggered_on_turn_end:
				await process_intent_group([Intent.new(hero, get_appropriate_target(hero, state.skill_triggered_on_turn_end), state.skill_triggered_on_turn_end)])
		
		for state in hero.States:
			if(!state.is_indefinite):
				state.turns_remaining -= 1
				if(state.turns_remaining < 1):
					states_to_remove.append(state)
		if(!states_to_remove.is_empty()):
			for state in states_to_remove:
				hero.States.erase(state)
				if state.skill_triggered_on_expiry:
					await process_intent_group([Intent.new(hero, get_appropriate_target(hero, state.skill_triggered_on_expiry), state.skill_triggered_on_expiry)])
	
	_update_panels()
	
	await get_tree().create_timer(end_of_round_wait).timeout
	
	# check if battle is over
	battle_is_over = _battle_over_check()
	
	# if battle is over, call relevant function
	if(battle_is_over):
		_end_battle()
		return
	
	# increment round
	current_round += 1
	
	# reset has_acted_this_round
	for hero in heroes:
		hero.has_acted_this_round = false
	for enemy in enemies:
		enemy.has_acted_this_round = false
	
	# call for player input
	
	# if no heroes can act, skip what follows
	var skip_input_phase = true
	
	for hero in heroes:
		if hero.can_act():
			skip_input_phase = false
			
	if(skip_input_phase):
		_get_enemy_intents()
	
	
	else:	
		# set active hero to first living hero
		active_hero_index = 0

		for h in heroes:
			if (h.can_act()):
				actionable_heroes.append(h)
		
		%PartyPanels.get_child(actionable_heroes[active_hero_index].place).on_action_begin()
		
		# TODO: failsafe for if no heroes can act?
		_open_main_command_menu()

func _end_battle():
	if(battle_outcome == BattleOutcomes.VICTORY):
		#var total_xp := 0
		#var total_gold := 0
		
		# TODO: don't give gold if enemy ran away
		#for enemy in enemies:
		#	if enemy.is_dead:
		#		total_xp += enemy.xp
		#		total_gold += enemy.gold
		
		print("You won!")
		
		# TODO: Actually award gold and XP instead of saying you are
		#print("Got %s EXP!" % total_xp)
		
		#for hero in party_data.heroes:
		#	@warning_ignore("integer_division")
		#	hero.xp += int(total_xp / heroes.size())
		#	if(hero.xp >= hero.get_exp_required(hero.level + 1)):
		#		hero.level_up()
		
	battle_over.emit(battle_outcome, formation_data)

func _battle_over_check() -> bool:
	var all_heroes_dead := true
	var all_enemies_dead := true
	
	# if all heroes are defeated, battle ends in DEFEAT
	for hero in heroes:
		if(!hero.is_defeated()):
			all_heroes_dead = false
	
	if(all_heroes_dead):
		battle_outcome = BattleOutcomes.DEFEAT
		return true

	# otherwise, if all enemies are dead, battle ends in VICTORY
	for enemy in enemies:
		if(!enemy.is_defeated()):
			all_enemies_dead = false
	
	if(all_enemies_dead):
		battle_outcome = BattleOutcomes.VICTORY
		return true
	
	# otherwise, if a character has successfully escaped, battle ends in ESCAPE
	if(escaped):
		battle_outcome = BattleOutcomes.ESCAPE
		return true
	
	# otherwise, return false
	return false

func _update_panels():
	for i in heroes.size():
		var h = heroes[i]
		var p = %PartyPanels.get_child(i)
		p.show()
		
		p.update(h)
	
	# update enemy panels
	for i in enemies.size():
		var e = enemies[i]
		var p = %EnemyPanels.get_child(i)
		
		if(e.is_dead):
			p.hide()
		p.update_hp(e.hp)
		p.update_name(e.c_name)
		p.update_state_bar(e.States)

func _next_hero():
	print("%s's action selected." % _get_active_hero().c_name)
	print(actionable_heroes.size())
	print(active_hero_index)
	print("%s ?= %s - 1" % [active_hero_index, actionable_heroes.size()])
	
	%PartyPanels.get_child(actionable_heroes[active_hero_index].place).on_action_end()
	if(active_hero_index == actionable_heroes.size() - 1):
		print("%s was last hero; initiating round." % _get_active_hero().c_name)
		_get_enemy_intents()
	else:
		active_hero_index += 1
		%PartyPanels.get_child(actionable_heroes[active_hero_index].place).on_action_begin()
		_open_main_command_menu()

func _on_command_menu_item_activated(index):
	var close_at_end = false
	
	print("_on_command_menu_item_activated: selected item at index %s" % index)
	# if the attack button is pressed:
	if(index == 0):
		if _get_active_hero().is_afraid():
			Gfx.draw_popup_band("Too scared to target enemies!")
			emit_signal("unavailable_option_selected")
		else:
			emit_signal("available_option_selected")
			print("Command selected: %s" % _get_active_hero().basic_attack.c_name)
			selected_skill = _get_active_hero().basic_attack
			
			close_at_end = true
			
			_open_enemy_menu(Menus.COMMAND, selected_skill.targeting_type)
	
	elif(index == 1):
		if(_get_active_hero().is_enraged()):
			Gfx.draw_popup_band("Too angry to defend!")
			emit_signal("unavailable_option_selected")
			print("Can't defend: %s is enraged" % _get_active_hero().c_name)
			return
		
		emit_signal("available_option_selected")
		print("Command selected: Defend")
		selected_skill = basic_defend
		
		close_at_end = true
		
		_open_enemy_menu(Menus.COMMAND, selected_skill.targeting_type)
	
	# if the skill button is pressed:
	elif(index == 2):
		
		if(_get_active_hero().skills.size() == 0):
			emit_signal("unavailable_option_selected")
			print("Can't open menu: %s has no skills" % _get_active_hero().c_name)
			Gfx.draw_popup_band("%s has no skills!" % _get_active_hero().c_name)
			return
		elif(_get_active_hero().is_silenced()):
			emit_signal("unavailable_option_selected")
			Gfx.draw_popup_band("%s can't remember their skills!" % _get_active_hero().c_name)
			print("Can't open menu: %s is silenced" % _get_active_hero().c_name)
			return
		
		emit_signal("available_option_selected")
		print("_on_command_menu_item_activated(2 = Skill): opening skill menu")
		# open the skill menu
		_open_skill_menu(_get_active_hero())
		
		# TEMP
		#_generate_skill_menu(_get_active_hero())
		
		close_at_end = true
		
	# if the item button is pressed, open the item menu
	elif(index == 3):
		if AlParty.inventory.is_empty():
			unavailable_option_selected.emit()
			Gfx.draw_popup_band("No useable items!")
			print("Can't open empty inventory")
			return
		elif _get_active_hero().is_embargoed() || _get_active_hero().is_enraged():
			unavailable_option_selected.emit()
			if _get_active_hero().is_embargoed():
				Gfx.draw_popup_band("%s is too clumsy to use items!" % _get_active_hero().c_name)
				print("Current hero is clumsy")
			else:
				Gfx.draw_popup_band("%s is too mad to use items!" % _get_active_hero().c_name)
				print("Current hero is enraged")
				
			print("Current hero is embargoed or enraged")
			return
		
		print("Opening item menu")
		available_option_selected.emit()
		_open_item_menu()
		
		_close_main_command_menu()
	
	elif(index == 4):		
		_get_active_hero().intent = Intent.new(_get_active_hero(), _get_active_hero(), basic_escape)
		
		close_at_end = false
		
		_close_main_command_menu()
		
		_next_hero()
	
	# close command menu
	if(close_at_end):
		cursor_memory_main[_get_active_hero().place] = index
		_close_main_command_menu()

func _on_command_menu_item_clicked(index, _at_position, _mouse_button_index):
	_on_command_menu_item_activated(index)

func _on_skill_menu_item_activated(index):
	var skill : SkillData = _get_active_hero().skills[index]
	
	# if player doesn't have resources, cancel and play sound
	if((skill.cost_type == CostTypes.MP && skill.cost_value > _get_active_hero().mp) ||
			(skill.cost_type == CostTypes.HP && skill.cost_value >= _get_active_hero().hp)):
		emit_signal("unavailable_option_selected")
		print("Not enough HP/MP!")
		return
	if(skill.required_state != "" && !_get_active_hero().has_state(skill.required_state)):
		emit_signal("unavailable_option_selected")
		print("%s missing required state for %s: %s" % [_get_active_hero().c_name, skill.c_name, skill.required_state])
		return
	
	elif skill.targets_ally() && _get_active_hero().is_enraged():
		emit_signal("unavailable_option_selected")
		Gfx.draw_popup_band("Too angry to target allies!")
		print("%s is berserk; can't target allies" % _get_active_hero().c_name)
		return
	elif skill.targets_enemy() && _get_active_hero().is_afraid():
		emit_signal("unavailable_option_selected")
		Gfx.draw_popup_band("Too afraid to target enemies!")
		print("%s is afraid; can't target enemies" % _get_active_hero().c_name)
		return
		
	
	# play sound
	emit_signal("available_option_selected")
	
	# set skill selection to chosen skill
	selected_skill = skill
	
	# save cursor memory
	cursor_memory_skill[_get_active_hero().place] = index
	
	# open targeting menu
	# TODO: if skill targets allies, open ally menu
	# TODO: special menus for all-targeted and self-targeted skills
	_close_skill_menu()
	_open_enemy_menu(Menus.SKILL, skill.targeting_type)

func _on_skill_menu_item_clicked(index, _at_position, _mouse_button_index):
	_on_skill_menu_item_activated(index)

func _on_skill_menu_item_selected(index):
	%DescriptionText.text = _get_active_hero().skills[index].description

func _on_skill_menu_gui_input(_event):
	pass

func _on_enemy_menu_item_activated(index):
	# PLACEHOLDER
	# Convert menu index to formation index
	
	# ;_;
	
	var enemy_menu = %MenuContainer.get_child(-1)
	
	var formation_index = enemy_menu.corresponding_indices[index]
	
	if(enemy_menu.targeted_side == enemy_menu.Sides.MONSTERS):
		_get_active_hero().intent = Intent.new(_get_active_hero(), enemies[formation_index], selected_skill)
	else:
		_get_active_hero().intent = Intent.new(_get_active_hero(), heroes[formation_index], selected_skill)
	
	_get_active_hero().intent.consumes_item = using_item
	_get_active_hero().intent.item_to_consume = item_to_use
	
	# reset item variables
	using_item = false
	item_to_use = null
	
	available_option_selected.emit()
	
	# close enemy menu
	_close_enemy_menu()
	
	# open next hero's menu
	_next_hero()

func _on_command_menu_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		# if the menu is currently open for the first party member, that ain't happening
		if(active_hero_index == 0):
			emit_signal("unavailable_option_selected")


func _on_enemy_menu_gui_input(_event):
	pass

func _create_damage_popup(text : String, c : Combatant, color := Color.WHITE, create_sublabel := false, sublabel_text : String = "", sublabel_color : Color = Color.FLORAL_WHITE):
	var damage_popup = floating_text.instantiate()
	damage_popup.Value = text
	damage_popup.Text_Color = color
	
	if(create_sublabel):
		damage_popup.set_sub_label(sublabel_text, sublabel_color)
	
	if(c is EnemyCombatant):
		damage_popup.position = enemy_damage_popup_pos[enemy_place_to_sprite_place[c.place]]
	else:
		damage_popup.position = pc_damage_popup_pos[c.place]
			
	add_child(damage_popup)

func _on_item_menu_item_activated(index):
	var item : ItemData = AlParty.inventory[%MenuContainer.get_child(-1).corresponding_indices[index]]
	
	if !item.usable_in_battle:
		emit_signal("unavailable_option_selected")
		print("%s can't be used in battle" % item.c_name)
		return
	
	emit_signal("available_option_selected")
	
	selected_skill = item.battle_skill
	using_item = item.consumed_on_use
	item_to_use = item
	
	_close_item_menu()
	_open_enemy_menu(Menus.ITEM, selected_skill.targeting_type)


func _on_item_menu_gui_input(_event):
	# if player cancelled, close the skill menu and return to the command menu
	pass

func _on_item_menu_item_selected(index):
	%DescriptionText.text = AlParty.inventory[%MenuContainer.get_child(-1).corresponding_indices[index]].description

func _get_dead_enemy_count() -> int:
	var count = 0
	
	for enemy in enemies:
		if enemy.is_dead:
			count += 1
	
	return count


func _on_command_menu_cancelled():
	if active_hero_index != 0:
		_close_main_command_menu()
		%PartyPanels.get_child(_get_active_hero().place).on_action_end()
		active_hero_index -= 1
		%PartyPanels.get_child(_get_active_hero().place).on_action_begin()
		_open_main_command_menu()
	else:
		Sfx.play_sound("invalid_selection")


func _on_skill_menu_cancelled():
	_close_skill_menu()
	_open_main_command_menu()


func _on_enemy_menu_cancelled():
	_close_enemy_menu()
	if(last_menu == Menus.COMMAND):
		_open_main_command_menu()
	elif(last_menu == Menus.SKILL):
		_open_skill_menu(_get_active_hero())
	elif(last_menu == Menus.ITEM):
		_open_item_menu()
	else:
		printerr("_on_enemy_menu_gui_input(): Invalid menu code: %s" % last_menu)


func _on_item_menu_cancelled():
	using_item = false
	_close_item_menu()
	_open_main_command_menu()

func add_enemy(e : EnemyCombatant, summon := false, sprite_pos : int = -1):
	if _living_enemies().size() >= enemy_cap():
		print("Enemy cap reached; can't add more enemies")
		return
	
	# add enemy sprite
	e.place = enemies.size()
	var new_sprite = enemy_sprite_template.instantiate()
	new_sprite.texture = e.sprite
	
	if summon:
		new_sprite.fade_in()
	enemy_sprites.add_child(new_sprite)
	
	if sprite_pos == -1:
		for i in free_enemy_sprite_positions.size():
			if free_enemy_sprite_positions[i] && (!summon || !formation_data.has_blacklist() || !formation_data.summon_blacklisted[i]):
				new_sprite.position = enemy_sprite_positions[i]
				free_enemy_sprite_positions[i] = false
				enemy_place_to_sprite_place.merge({e.place :  i}, true)
				break
	else:
		if !free_enemy_sprite_positions[sprite_pos]:
			printerr("Target sprite position already occupied; continuing anyway")
		new_sprite.position = enemy_sprite_positions[sprite_pos]
		free_enemy_sprite_positions[sprite_pos] = false
		enemy_place_to_sprite_place.merge({e.place : sprite_pos}, true)
	
	# add enemy panel
	%EnemyPanels.add_child(enemy_panel_template.instantiate())
	
	# add enemy
	add_child(e)
	e.place = enemies.size()
	enemies.append(e)

func kill_enemy(e : EnemyCombatant):
	%EnemySprites.get_child(e.place).do_death_animation()
	
	# free sprite slot
	free_enemy_sprite_positions[enemy_place_to_sprite_place[e.place]] = true
	
	if e.has_death_effect():
		var death_intent : Intent = e.ai_script.get_intent(e, enemies, heroes, current_round, AIScript.ActionTypes.DEATH)
		
		if death_intent:
			triggered_skill_queue.append(death_intent)

func enemy_cap() -> int:
	return enemy_sprite_positions.size()

func process_triggered_skill_queue():
	process_intent_group(triggered_skill_queue)
	
	triggered_skill_queue.clear()
	
func get_appropriate_target(u : Combatant, s : SkillData) -> Combatant:
	match s.targeting_type:
		s.TargetingTypes.ENEMY_ONE, s.TargetingTypes.ENEMY_RANDOM, s.TargetingTypes.ENEMY_ALL:
			if u is HeroCombatant:
				return _living_enemies().pick_random()
			elif u is EnemyCombatant:
				return _living_heroes().pick_random()
		s.TargetingTypes.ALLY_ONE, s.TargetingTypes.ALLY_ALL, s.TargetingTypes.ALLY_RANDOM:
			if u is HeroCombatant:
				return _living_heroes().pick_random()
			elif u is EnemyCombatant:
				return _living_enemies().pick_random()	
		s.TargetingTypes.SELF:
			return u
		s.TargetingTypes.DEAD_ALLY:
			if u is HeroCombatant:
				return _dead_heroes().pick_random()
			elif u is EnemyCombatant:
				return _dead_enemies().pick_random()
	return null
	
#func _generate_skill_menu(c : Combatant) -> void:
	#var menu = skill_menu_template.duplicate(DUPLICATE_SIGNALS)
	#%MenuContainer.add_child(menu)
	#menu.build_skill_menu_from_combatant(c)
	#
	#return

#func _generate_item_menu() -> void:
	#var menu = item_menu_template.duplicate()
	#%MenuContainer.add_child(menu)
	#menu.build_item_use_menu(AlParty.inventory)
	#
	#return
