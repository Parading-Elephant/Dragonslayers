extends Node

enum Scenes { OPENING, TITLE, MAP, BATTLE, TOWN, LOOTING, EVENT }
var next_scene : Scenes

const MONSTER_SKILL_CAP := 8
const debug_mode := true
var show_hidden_status_icons = debug_mode

var party_data : PartyData = preload("res://data/party.tres")
var encounter_formation : FormationData = preload("res://data/formations/test_formation_ogre.tres")
var lair_to_load : LairData = preload("res://data/lairs/test_lair_ogre.tres")
var town_to_load : TownData
@export var initial_year := 0
var year := 0
@export var initial_day := 0
var day := 0
@export var inventory : Array[ItemData]
@export var INITIAL_LOCATION : String = "test_town_1"
var initial_gold = 500
# id : resource
var character_dictionary : Dictionary = {}
# id : resource
var patron_dictionary : Dictionary = {"joe" : preload("res://data/towns/patrons/joe_p.tres"), "lad" : preload("res://data/towns/patrons/lad_p.tres"), "werdna" : preload("res://data/towns/patrons/werdna_p.tres"), "dee" : preload("res://data/towns/patrons/dee_p.tres"),
	"eleanor" : preload("res://data/towns/patrons/eleanor_p.tres"), "fahrenheit" : preload("res://data/towns/patrons/fahrenheit_p.tres"), "fighter1" : preload("res://data/towns/patrons/fighter1_p.tres"), "nestor" : preload("res://data/towns/patrons/nestor_p.tres"),
	"player" : preload("res://data/towns/patrons/player_p.tres"), "edward" : preload("res://data/towns/patrons/edward_p.tres"), "chef" : preload("res://data/towns/patrons/chef_p.tres"), "bronte" : preload("res://data/towns/patrons/bronte_p.tres"),
	"black_knight" : preload("res://data/towns/patrons/black_knight_p.tres"), "rip_van_winkle" : preload("res://data/towns/patrons/rip_van_winkle_p.tres"), "ray" : preload("res://data/towns/patrons/ray_p.tres"), "pierre" : preload("res://data/towns/patrons/pierre_p.tres"),
	"the_immortal" : preload("res://data/towns/patrons/the_immortal_p.tres")}
var patron_met : Dictionary = {}
# patron.id : tavern.id
var patron_locations : Dictionary = {"joe" : "test_tavern_1", "lad" : "test_tavern_1", 
	"werdna" : "null", "dee" : "town_2_tavern", "eleanor" : "royal_city_tavern", "fighter1" : "town_2_tavern", "fahrenheit" : "town_2_tavern", 
	"nestor" : "test_tavern_1", "chef" : "town_2_tavern", "edward" : "royal_city_tavern", "bronte" : "royal_city_tavern", 
	"black_knight" : "town_4_tavern", "rip_van_winkle" : "town_4_tavern", "ray" : "royal_city_tavern", 
	"pierre" : "oasis_tavern", "player" : "nowhere", "the_immortal_p" : "nowhere"}
# lair.id : bool
var location_dictionary : Dictionary = {"lions_den": preload("res://data/lairs/lions_den.tres"), "test_lair_ogre" : preload("res://data/lairs/test_lair_ogre.tres"), "pleistocene_vestige" : preload("res://data/lairs/pleistocene_vestige.tres"), 
	"where_the_goat_stopped" : preload("res://data/lairs/where_the_goat_stopped.tres"), "test_town_1" : preload("res://data/towns/test_town_1.tres"), "test_lair" : preload("res://data/lairs/test_lair.tres"), "nameless_ruin" : preload("res://data/lairs/nameless_ruin.tres"),
	"newmade_nest" : preload("res://data/lairs/newmade_nest.tres"), "dont_click" : preload("res://data/lairs/dont_click_on_this_one.tres"), "the_pinnacle" : preload("res://data/lairs/the_pinnacle.tres"), "test_town_2" : preload("res://data/towns/test_town_2.tres"), "sleepy_hollow" : preload("res://data/lairs/sleepy_hollow.tres"),
	"giants_garden" : preload("res://data/lairs/giants_garden.tres"), "plateau" : preload("res://data/lairs/plateau.tres"), "riverbed" : preload("res://data/lairs/riverbed.tres"),
	"buried_chamber" : preload("res://data/lairs/buried_chamber.tres"), "chapel" : preload("res://data/lairs/chapel.tres"), "swiss_earth" :  preload("res://data/lairs/swiss_earth.tres"),
	}
var shop_dictionary : Dictionary = {}
var item_dictionary : Dictionary = {}
var enemy_dictionary : Dictionary = {}
var save_dirs : Array[String] = ["save1", "save2", "save3"]

# MAP
#var lair_clear_statuses : Dictionary = {"lions_den" : false, "test_lair_ogre" : false, "pleistocene_vestige" : false, "where_the_goat_stopped" : false, "test_lair" : false, "nameless_ruin" : false, "newmade_nest" : false, "dont_click" : false, "the_pinnacle" : false, "giants_garden" : false, "sleepy_hollow" : false}
var lair_clear_statuses : Dictionary = {}
var location_known_statuses : Dictionary = {}
var player_position : Vector2
var currently_traveling : bool = false
var queued_event : EventData
var selected_location : String
var last_location : String
var event_flags: EventFlags = EventFlags.new()

# IDK
var fame : int = 0
var sin : int = 0
var lairs_cleared : int = 0
var empty_item = preload("res://data/items/equipment/empty.tres")
var skill_dictionary : Dictionary = {}

var main

# Called when the node enters the scene tree for the first time.
func _ready():
	for save_dir in save_dirs:
		DirAccess.make_dir_absolute("user://%s" % save_dir)
		DirAccess.make_dir_absolute("user://%s/heroes" % save_dir)
		DirAccess.make_dir_absolute("user://%s/shops" % save_dir)
	
	#initialize_file()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func add_to_party(hero_id : String):
	var hero : HeroData = character_dictionary[hero_id]
	hero.build_final_stats()
	party_data.heroes.append(hero)
	patron_locations[hero_id] = "none"

func remove_from_party(index : int, location_id : String, place_at_location : bool = true):
	var hero = party_data.heroes[index]
	
	if(place_at_location && hero.id != "lad"):
		patron_locations[party_data.heroes[index].id] = location_id
	if hero.id == "lad":
		for n in 4:
			hero.unequip(n)
	
	# remove hero from party
	party_data.heroes.remove_at(index)

func remove_from_party_by_id(id : String):
	party_data.heroes.erase(character_dictionary[id])

func new_game():
	initialize_file()
	open_map_screen()

func save_game(save_dir : String):
	event_flags.save_game(save_dir)
	
	var new_save = GameSave.new()
	new_save.gold = party_data.gold
	new_save.fame = fame
	new_save.sin = sin
	new_save.lairs_cleared = lairs_cleared
	new_save.party = party_data.to_string_array()
	new_save.inventory = inventory
	new_save.patron_locations = patron_locations
	new_save.patron_met = patron_met
	new_save.lair_clear_statuses = lair_clear_statuses
	new_save.location_known_statuses = location_known_statuses
	new_save.day = day
	new_save.year = year
	new_save.player_position = player_position
	new_save.last_location = last_location

	for key in character_dictionary.keys():
		var h_save = HeroSave.new(character_dictionary[key])
		h_save.save_to_file(save_dir)
	for key in shop_dictionary.keys():
		var s_save = ShopSave.new(shop_dictionary[key])
		s_save.save_to_file(save_dir)

	new_save.save_to_file(save_dir)

func load_game(save_dir : String):
	var save : GameSave = load("user://%s/save.tres" % save_dir)
	event_flags.load_game(save_dir)
	
	party_data.gold = save.gold
	fame = save.fame
	sin = save.sin
	lairs_cleared = save.lairs_cleared
	inventory = save.inventory
	patron_locations = save.patron_locations
	patron_met = save.patron_met
	lair_clear_statuses = save.lair_clear_statuses
	location_known_statuses = save.location_known_statuses
	day = save.day
	year = save.year
	player_position = save.player_position
	last_location = save.last_location
	
	for key in character_dictionary.keys():
		# TODO: check if save exists first
		var h_save_path = HeroSave.save_game_path(key, save_dir)
		load(h_save_path)
		var h_save := load(h_save_path)
		if h_save:
			load_hero(h_save)
	for key in shop_dictionary.keys():
		var s_save : ShopSave = load(ShopSave.save_game_path(key, save_dir))
		if s_save:
			load_shop(s_save)
	for key in location_dictionary.keys():
		if !location_known_statuses.has(key):
			location_known_statuses.merge({key : false})
			if location_dictionary[key] is LairData:
				lair_clear_statuses.merge({key : false})
	
	# set Nestor's profs based on OldWarriorStatus event flag
	if event_flags.nestor_stage >= 1:
		# disable axe prof
		character_dictionary["nestor"].weapon_proficiencies[7] = false
	if event_flags.nestor_stage >= 2:
		# disable heavy prof
		character_dictionary["nestor"].armor_proficiencies[3] = false
	
	party_data.from_string_array(save.party)
	
	open_map_screen()

func load_hero(s : HeroSave):
	var h : HeroData = character_dictionary[s.id]
	
	h.level = s.level
	h.xp = s.xp
	
	h.max_hp_m = s.max_hp_m
	h.max_mp_m = s.max_mp_m
	h.patk_m = s.patk_m
	h.pdef_m = s.pdef_m
	h.matk_m = s.matk_m
	h.mdef_m = s.mdef_m
	h.spd_m = s.spd_m
	h.eva_m = s.eva_m
	
	h.equipped_items = s.equipped_items
	h.skills = s.skills
	h.monster_abilities = s.monster_abilities
	
	h.share = s.share
	h.battle_count = s.battle_count
	
	h.build_final_stats()
	h.remove_bugged_skills()

func load_shop(sv : ShopSave):
	var sh : ShopData = shop_dictionary[sv.id]
	
	for item_id in sv.purchase_counts.keys():
		for i in sh.items.size():
			if sh.items[i].id == item_id:
				if sh.stock_counts[i] != -1:
					sh.stock_counts[i] -= sv.purchase_counts[item_id]
					continue
	
	sh.purchase_counts = sv.purchase_counts

func initialize_file():
	event_flags.initialize()
	# build skill dictionary
	var skilldata_dir = DirAccess.open("res://data/skills/")
	
	skilldata_dir.list_dir_begin()
	var file_name = skilldata_dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			print("Found file: %s" % file_name)
			var current_skill = ResourceLoader.load("res://data/skills/%s" % file_name)
			#current_skill.id = file_name.replace(".tres", "") # horrible hack, gone now
			if !current_skill.id || current_skill.id == "":
				printerr("Skill has no id!")
			elif skill_dictionary.has(current_skill.id):
				printerr("Dictionary already has skill id '%s'" % current_skill.id)
			else:
				skill_dictionary.merge({current_skill.id : current_skill})
		
		file_name = skilldata_dir.get_next()
	
	build_item_dict()
	build_location_dict()
	build_enemy_dict()
	build_shop_dict()

	#load_game()
	
	character_dictionary.clear()
	var herodata_dir = DirAccess.open("res://data/heroes/")
	
	herodata_dir.list_dir_begin()
	file_name = herodata_dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			print("Found file: %s" % file_name)
			var current_hero = ResourceLoader.load("res://data/heroes/%s" % file_name, "", 2)
			current_hero.id = file_name.replace(".tres", "")
			character_dictionary.merge({current_hero.id : current_hero})
			
		file_name = herodata_dir.get_next()
	
	for hero in party_data.heroes:
		hero.build_final_stats()
	
	# build patron listing
	for patron_id in patron_dictionary.keys():
		patron_met.merge({patron_id : false})
	
	inventory.clear()
	
	# clear item purchase counts
	for shop_data : ShopData in shop_dictionary.values():
		shop_data.purchase_counts = {}
	party_data = preload("res://data/initial_party.tres")
	
	day = initial_day
	year = initial_year
	fame = 0
	sin = 0
	lairs_cleared = 0
	party_data.gold = initial_gold
	
	# map stuff
	selected_location = "test_town_1"
	last_location = "test_town_1"

func load_location(location : Location):
	if(location.location_data is LairData):
		if location.location_data.entry_event:
			lair_to_load = location.location_data
			encounter_formation = lair_to_load.formation
			queued_event = lair_to_load.entry_event
			event_flags.next_event = queued_event
			Transition.fade_to_color(Color.WHITE)
			await Transition.fade_complete
			get_tree().change_scene_to_file("res://event.tscn")
		else:
			lair_to_load = location.location_data
			encounter_formation = lair_to_load.formation
			Transition.fade_to_color(Color.WHITE)
			await Transition.fade_complete
			get_tree().change_scene_to_file("res://battle.tscn")
	elif(location.location_data is TownData):
		town_to_load = location.location_data
		Transition.fade_to_color(Color.WHITE)
		await Transition.fade_complete
		get_tree().change_scene_to_file("res://town.tscn")

func on_battle_end(outcome : BattleScreen.BattleOutcomes, formation : FormationData):
	if(outcome == BattleScreen.BattleOutcomes.DEFEAT):
		# TODO: game over
		Transition.fade_to_color(Color.RED)
		await Transition.fade_complete
		#get_tree().change_scene_to_file("res://game_over.tscn")
		main.show_game_over()
	elif(outcome == BattleScreen.BattleOutcomes.ESCAPE):
		open_map_screen()
	elif(outcome == BattleScreen.BattleOutcomes.VICTORY):
		match formation.type:
			FormationData.BattleTypes.LAIR:
				Transition.fade_to_color(Color.WHITE)
				await Transition.fade_complete
				get_tree().change_scene_to_file("res://looting.tscn")
			FormationData.BattleTypes.EVENT:
				queued_event = formation.post_battle_event
				open_event_screen()
	elif(outcome == BattleScreen.BattleOutcomes.NON_GAME_OVER_DEFEAT):
		pass

func on_looting_end():
	lair_clear_statuses[lair_to_load.id] = true
	
	# if lair has skill, trigger flesh scene
	if lair_to_load.has_skill:
		queued_event = preload("res://data/events/flesh.tres")
		event_flags.next_event = queued_event
		open_event_screen()
	# otherwise, skip to the map
	else:
		queued_event = preload("res://data/events/flesh_fake.tres")
		event_flags.next_event = queued_event
		open_event_screen()
		#open_map_screen()

func open_battle_screen():
	Transition.fade_to_color(Color.WHITE)
	await Transition.fade_complete
	get_tree().change_scene_to_file("res://battle.tscn")

func open_town_screen():
	Transition.fade_to_color(Color.WHITE)
	await Transition.fade_complete
	get_tree().change_scene_to_file("res://town.tscn")

func open_looting_screen():
	Transition.fade_to_color(Color.WHITE)
	await Transition.fade_complete
	get_tree().change_scene_to_file("res://looting.tscn")

func open_map_screen():
	var transition_color : Color
	
	if(currently_traveling):
		transition_color = Color.BLACK
	else:
		transition_color = Color.WHITE
	
	Transition.fade_to_color(transition_color)
	await Transition.fade_complete
	get_tree().change_scene_to_file("res://map.tscn")

func open_event_screen():
	Transition.fade_to_color(Color.BLACK)
	await Transition.fade_complete
	get_tree().change_scene_to_file("res://event.tscn")

func open_title_screen():
	Transition.fade_to_color(Color.WHITE, 0.2)
	await Transition.fade_complete
	get_tree().change_scene_to_file("res://main_menu.tscn")

func build_item_dict():
	item_dictionary = {}
	var item_dir1 = DirAccess.open("res://data/items/consumables/")
	
	item_dir1.list_dir_begin()
	var file_name = item_dir1.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			print("Found file: %s" % file_name)
			var current_item = load("res://data/items/consumables/%s" % file_name)
			current_item.id = file_name.replace(".tres", "")
			item_dictionary.merge({current_item.id : current_item})
			set_item_icon(current_item)
		
		file_name = item_dir1.get_next()
	
	var item_dir2 = DirAccess.open("res://data/items/equipment/")
	item_dir2.list_dir_begin()
	file_name = item_dir2.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			print("Found file: %s" % file_name)
			var current_item = load("res://data/items/equipment/%s" % file_name)
			current_item.id = file_name.replace(".tres", "")
			item_dictionary.merge({current_item.id : current_item})
			set_item_icon(current_item)
		
		file_name = item_dir2.get_next()

func set_item_icon(itm : ItemData):
	if itm is EquipmentData:
		if itm.type == itm.EquipmentTypes.ARMOR:
			if itm.a_subtype == itm.ArmorSubtypes.TORSO:
				if itm.a_class == itm.ArmorClasses.LIGHT:
					itm.icon = preload("res://img/icons/items/torso_l.png")
				elif itm.a_class == itm.ArmorClasses.MEDIUM:
					itm.icon = preload("res://img/icons/items/torso_m.png")
				elif itm.a_class == itm.ArmorClasses.HEAVY:
					itm.icon = preload("res://img/icons/items/torso_h.png")
			elif itm.a_subtype == itm.ArmorSubtypes.SHIELD:
				if itm.a_class == itm.ArmorClasses.LIGHT:
					itm.icon = preload("res://img/icons/items/shield_l.png")
				elif itm.a_class == itm.ArmorClasses.MEDIUM:
					itm.icon = preload("res://img/icons/items/shield_m.png")
				elif itm.a_class == itm.ArmorClasses.HEAVY:
					itm.icon = preload("res://img/icons/items/shield_h.png")
			elif itm.a_subtype == itm.ArmorSubtypes.HEAD:
				if itm.a_class == itm.ArmorClasses.LIGHT:
					itm.icon = preload("res://img/icons/items/helm_l.png")
				elif itm.a_class == itm.ArmorClasses.MEDIUM:
					itm.icon = preload("res://img/icons/items/helm_m.png")
				elif itm.a_class == itm.ArmorClasses.HEAVY:
					itm.icon = preload("res://img/icons/items/helm_h.png")
			elif itm.a_subtype == itm.ArmorSubtypes.FEET:
				if itm.a_class == itm.ArmorClasses.LIGHT:
					itm.icon = preload("res://img/icons/items/boots_l.png")
				elif itm.a_class == itm.ArmorClasses.MEDIUM:
					itm.icon = preload("res://img/icons/items/boots_m.png")
				elif itm.a_class == itm.ArmorClasses.HEAVY:
					itm.icon = preload("res://img/icons/items/boots_h.png")
		elif itm.type == itm.EquipmentTypes.WEAPON:
			if itm.w_class == itm.WeaponClasses.DAGGER:
				itm.icon = preload("res://img/icons/items/knife.png")
			if itm.w_class == itm.WeaponClasses.SWORD:
				itm.icon = preload("res://img/icons/items/sword.png")
			elif itm.w_class == itm.WeaponClasses.CLUB:
				itm.icon = preload("res://img/icons/items/club.png")
			elif itm.w_class == itm.WeaponClasses.BOW:
				itm.icon = preload("res://img/icons/items/bow.png")
			elif itm.w_class == itm.WeaponClasses.LANCE:
				itm.icon = preload("res://img/icons/items/lance.png")
			elif itm.w_class == itm.WeaponClasses.STAFF:
				itm.icon = preload("res://img/icons/items/staff.png")
			elif itm.w_class == itm.WeaponClasses.AXE:
				itm.icon = preload("res://img/icons/items/axe.png")
		elif itm.type == itm.EquipmentTypes.ACCESSORY:
			itm.icon = preload("res://img/icons/items/ring.png")
	else:
		itm.icon = preload("res://img/icons/items/bag.png")

func build_location_dict():
	var lair_dir = DirAccess.open("res://data/lairs/")
	var town_dir = DirAccess.open("res://data/towns/")
	
	location_dictionary = {}
	
	lair_dir.list_dir_begin()
	var file_name = lair_dir.get_next()
	while file_name != "":
		print("Found file: %s" % file_name)
		if file_name.ends_with(".tres") || file_name.ends_with(".tres.remap"):
			var current_lair = load("res://data/lairs/%s" % file_name)
			current_lair.id = file_name.replace(".tres", "")
			location_dictionary.merge({current_lair.id : current_lair})
		
		file_name = lair_dir.get_next()
	
	lair_dir.list_dir_end()
	
	town_dir.list_dir_begin()
	file_name = town_dir.get_next()
	while file_name != "":
		print("Found town: %s" % file_name)
		if file_name.ends_with(".tres") || file_name.ends_with(".tres.remap"):
			var current_town = load("res://data/towns/%s" % file_name)
			current_town.id = file_name.replace(".tres", "")
			location_dictionary.merge({current_town.id : current_town})
		
		file_name = town_dir.get_next()
	town_dir.list_dir_end()
	
	# build location_known_statuses and lair_cleared_statuses
	location_known_statuses = {}
	
	print("LOCATIONS KNOWN:")
	for id in location_dictionary.keys():
		print("%s: %s" % [id, location_dictionary[id].initially_known])
		location_known_statuses.merge({ id : location_dictionary[id].initially_known })
		if location_dictionary[id] is LairData:
			lair_clear_statuses.merge({ id : false})
	if location_dictionary.is_empty():
		printerr("Location dictionary empty")
	
	return

func build_shop_dict():
	shop_dictionary = {}
	
	var dir = DirAccess.open("res://data/towns/shops")
	dir.list_dir_begin()
	
	var file_name = dir.get_next()
	while file_name != "":
		print("Found item: %s" % file_name)
		if file_name.ends_with(".tres"):
			var current_enemy = load("res://data/towns/shops/%s" % file_name)
			current_enemy.id = file_name.replace(".tres", "")
			shop_dictionary.merge({current_enemy.id : current_enemy})
		
		file_name = dir.get_next()
	
	dir.list_dir_end()
	return

func build_enemy_dict():
	var enemy_dir = DirAccess.open("res://data/monsters/")
	enemy_dir.list_dir_begin()
	
	enemy_dictionary = {}
	
	var file_name = enemy_dir.get_next()
	while file_name != "":
		print("Found enemy: %s" % file_name)
		if file_name.ends_with(".tres"):
			var current_enemy = load("res://data/monsters/%s" % file_name)
			current_enemy.id = file_name.replace(".tres", "")
			enemy_dictionary.merge({current_enemy.id : current_enemy})
		
		file_name = enemy_dir.get_next()
	
	enemy_dir.list_dir_end()
	return

func open_next_scene():
	if next_scene == Scenes.OPENING:
		open_title_screen()
	elif next_scene == Scenes.TITLE:
		open_title_screen()
	elif next_scene == Scenes.MAP:
		open_map_screen()
	elif next_scene == Scenes.BATTLE:
		open_battle_screen()
	elif next_scene == Scenes.TOWN:
		open_town_screen()
	elif next_scene == Scenes.EVENT:
		open_event_screen()

func obtain_item(i):
	if i is ItemData:
		inventory.append(i)
	elif i is String:
		if item_dictionary.has(i):
			inventory.append(item_dictionary[i])
		else:
			printerr("ERROR: AlParty.obtain_item(i): string %s not found in item_dictionary" % i)
	else:
		printerr("ERROR: AlParty.obtain_item(i): i must be ItemData or String; was %s" % i.typeof())
	return
