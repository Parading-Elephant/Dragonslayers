extends Control
signal ui_accept
signal ui_cancel

@export var d : EventData

@onready var dialogue_box_panel : Panel = %DialogueBoxPanel
@onready var speaker_portrait : TextureRect = %SpeakerPortrait
@onready var speaker_name : Label = %SpeakerName
@onready var current_line : Label = %CurrentLine
@onready var choice_list : ItemList = %ChoiceList
@onready var separator = %Line2D
@onready var unboxed_text = %UnboxedText
@onready var animation_player = %AnimationPlayer
@onready var sprites = $Sprites
@onready var skill_deletion_menu = $SkillDeletionMenu


var choice : int
var outcome : int

var next_scene_type : AlParty.Scenes
var next_scene_data : Resource

# Called when the node enters the scene tree for the first time.
func _ready():
	# load event from EventFlags
	d = AlParty.event_flags.next_event
	
	# set next screen to event.next_screen
	next_scene_type = d.next_screen
	
	# initialize variables?
	for node in sprites.get_children():
		sprites.remove_child(node)
	
	# fade in
	Transition.fade_into_scene()
	
	# grab focus
	grab_focus()
	
	# play music
	Bgm.change_theme(d.bgm_id)
	
	# call event
	await call(d.function_name)
	
	wrapup()

func _set_lair_cleared(id : String):
	AlParty.lair_clear_statuses[id] = true
	return

func _on_gui_input(event):
	if Input.is_action_just_pressed("ui_accept"):
		ui_accept.emit()
	if Input.is_action_pressed("ui_skip"):
		ui_accept.emit()

func push(speaker_id : String, text : String, color := Color.WHITE):
	dialogue_box_panel.show()
	unboxed_text.hide()
	
	if speaker_id == "none":
		speaker_portrait.hide()
		speaker_name.hide()
		separator.hide()
	else:
		speaker_portrait.texture = AlParty.character_dictionary[speaker_id].portrait
		speaker_name.text = AlParty.character_dictionary[speaker_id].c_name
		speaker_portrait.show()
		speaker_name.show()
		separator.show()
	
	current_line.self_modulate = color
	current_line.text = text
	await ui_accept
	
	return

func push_choice(choices : Array[String]):
	choice_list.clear()
	
	for choice in choices:
		choice_list.add_item(choice)
	
	choice_list.show()
	choice_list.select(0)
	choice_list.grab_focus()
	
	await choice_list.item_activated
	
	choice_list.hide()
	grab_focus()
	
	return

func push_unboxed(str : String):
	unboxed_text.text = str
	
	dialogue_box_panel.hide()
	unboxed_text.show()
	animation_player.play("fade_text_in")

func display_sprite(sprite : Texture2D, position : Vector2 = Vector2(416, 260), fade_time : float = 2.0, mod : Color = Color(0.1, 0.1, 0.1)):
	var new_sprite = Sprite2D.new()
	new_sprite.texture = sprite
	new_sprite.position = position
	new_sprite.self_modulate = Color(mod, 0)
	sprites.add_child(new_sprite)
	
	var tween = create_tween()
	tween.tween_property(new_sprite, "self_modulate", modulate, fade_time)

func _on_choice_list_item_activated(index):
	choice = index

# called at the end of an event
func wrapup():
	# mark event as seen
	AlParty.event_flags.event_occurred_dict[d.id] = true

	AlParty.next_scene = next_scene_type
	if next_scene_data != null:
		if next_scene_data is LairData:
			AlParty.lair_to_load = next_scene_data
		elif next_scene_data is FormationData:
			AlParty.encounter_formation = next_scene_data
		elif next_scene_data is TownData:
			AlParty.town_to_load = next_scene_data
	
	# load next scene
	AlParty.open_next_scene()

### GENERIC EVENTS
func flesh_query():
	next_scene_type = AlParty.Scenes.MAP
	# present "Eat of its flesh?" as unboxed text
	pass
	push_unboxed("Eat of its flesh?")
	
	# push choice
	await push_choice(["Yes", "No"])
	if choice == 0:
		# play crunch noises (wait for the sound to finish)
		pass
		
		# reduce player's stats
		var stat = AlParty.lair_to_load.absorb_penalty_stat
		var value = AlParty.lair_to_load.absorb_penalty_value
		
		var stat_str : String
		var value_str := str(value)
		
		if stat == LairData.Stats.HP:
			AlParty.party_data.heroes[0].max_hp_m -= value
			stat_str = "Max HP"
		elif stat == LairData.Stats.MP:
			AlParty.party_data.heroes[0].max_mp_m -= value
			stat_str = "Max MP"
		elif stat == LairData.Stats.PATK:
			AlParty.party_data.heroes[0].patk_m -= value
			stat_str = "P.ATK"
		elif stat == LairData.Stats.PDEF:
			AlParty.party_data.heroes[0].pdef_m -= value
			stat_str = "P.DEF"
		elif stat == LairData.Stats.MATK:
			AlParty.party_data.heroes[0].matk_m -= value
			stat_str = "M.ATK"
		elif stat == LairData.Stats.MDEF:
			AlParty.party_data.heroes[0].mdef_m -= value
			stat_str = "M.DEF"
		elif stat == LairData.Stats.SPD:
			AlParty.party_data.heroes[0].spd_m -= value
			stat_str = "SPD"
		else:
			printerr("flesh_query(): LairData.absorb_penalty_stat is set to invalid value: %s" % stat)
		
		# push message
		await push("none", "%s decreased by %s." % [stat_str, value_str], Color.RED)
		
		# grant player skill
		#AlParty.party_data.heroes[0].skills.append(AlParty.lair_to_load.skill_absorbed)
		AlParty.party_data.heroes[0].monster_abilities.append(AlParty.lair_to_load.generate_ability_resource())
		
		# push message
		await push("none", "Learned %s." % AlParty.lair_to_load.skill_absorbed.c_name)
		
		# open skill forget dialogue if skill count = 9
		if AlParty.character_dictionary["player"].monster_abilities.size() == AlParty.MONSTER_SKILL_CAP + 1:
			await push("none", "...!")
			dialogue_box_panel.hide()
			skill_deletion_menu.open()
			await skill_deletion_menu.done
			skill_deletion_menu.hide()
			grab_focus()
			await push("none", "Regained %s." % [skill_deletion_menu.deleted_ability.get_stat_modifier_text(true)])
			await push("none", "Forget %s." % skill_deletion_menu.deleted_ability.get_skill_name(), Color.RED)
		
	elif choice == 1:
		pass

func flesh_query_inedible():
	next_scene_type = AlParty.Scenes.MAP
	# present "Eat of its flesh?" as unboxed text
	pass
	push_unboxed("Eat of its flesh?")
	
	# push choice
	await push_choice(["Yes", "No"])
	if choice == 0:
		# play crunch noises (wait for the sound to finish)
		pass
		
		# lol
		await push("none", "...Ow! You broke a tooth!")
		
	elif choice == 1:
		pass

### INDIVIDUAL EVENT FUNCTIONS BELOW THIS POINT
func z_joe_demand():
	next_scene_type = AlParty.Scenes.MAP
	
	await push("joe", "So I've been thinking...")
	await push("joe", "I've been doing a whole lot more than 10% of the work, haven't I? I deserve a bigger share.")
	await push("joe", "40%, say.")
	await push_choice(["Yes", "No"])
	if choice == 0:
		pass
	if choice == 1:
		await push("joe", "Sorry, I didn't quite catch that. You said \"yes\", right?")
		await push_choice(["Yes", "No"])
		if choice == 1:
			await push("joe", "L + ratio + Lv. 1 + 0% + Armor: Light + dead on the first turn + <Empty>")
			await push("none", "Joe left the party.", Color.RED)
			outcome = 0
		if choice == 0:
			pass
	if choice == 0:
		await push("joe", "I'm so glad you see things my way.")
		outcome = 1
	
	if outcome == 0:
		AlParty.remove_from_party_by_id("joe")
		AlParty.event_flags.joe_stage = EventFlags.JoeStages.NEW_SHARE_REJECTED
	
	if outcome == 1:
		AlParty.character_dictionary["joe"].share = 0.4
		AlParty.event_flags.joe_stage = EventFlags.JoeStages.NEW_SHARE_ACCEPTED

func z_nestor_axe():
	var nestor : HeroData = AlParty.character_dictionary["nestor"]
	# dialogue
	await push("none", "Early one morning, you awaken to the sight of Nestor examining his axe. He gives it a swing and winces.")
	await push("nestor", "If I could only blame it on rust! But I've kept it in good shape all these years.")
	await push("nestor", "Better shape than myself.")
	await push("nestor", "Good morning, boy.")
	await push("player", "Morning. Axe giving you trouble?")
	await push("nestor", "Yes.")
	await push("none", "He lifts it over his head. His arms quiver with effort.")
	await push("nestor", "Truth is, I can't bring this thing down anymore—not with enough force to cleave a skull.")
	await push("player", "I'm sorry to hear that.")
	await push("nestor", "Don't be. I've gotten more years out of my arms than most.")
	await push("nestor", "But now...")
	await push("none", "He hands the weapon over.")
	await push("nestor", "...It's time I hung up my axe for good.")
	await push("nestor", "Good thing I'm a fair hand with a sword, eh?")
	await push("none", "Nestor can no longer equip axes.", Color.RED)
	
	# set event flag; remove axe prof and axe (if equipped)
	AlParty.event_flags.nestor_stage = EventFlags.NestorStages.NO_AXE_PROF
	
	nestor.weapon_proficiencies[EquipmentData.WeaponClasses.AXE] = false
	if nestor.equipped_items[0].w_class == EquipmentData.WeaponClasses.AXE:
		nestor.unequip(0)

func z_nestor_heavy():
	var nestor : HeroData = AlParty.character_dictionary["nestor"]
	# TEXT
	await push("none", "Nestor is lagging behind. Hills always give him trouble, but you're over the crest and he still hasn't caught up.")
	await push("nestor", "Don't wait up on my account! I'll be with you shortly!")
	await push("none", "He puts on a burst of speed. By the time he reaches your side, he's pale-faced and panting.")
	await push("nestor", "I don't like to say it, but this stuff is heavier than it used to be. It might be too much for these old bones to bear.")
	await push("player", "We can wait while you change.")
	await push("nestor", "Thank you kindly, but I'll be good for today. Tomorrow, though...")
	
	await push("none", "Nestor can no longer equip heavy armor.", Color.RED)
	
	# set event flag; remove heavy armor prof and heavy armor (if equipped)
	AlParty.event_flags.nestor_stage = EventFlags.NestorStages.NO_HEAVY_PROF
	AlParty.character_dictionary["nestor"].armor_proficiencies[3] = false
	
	for i in range(1, 4):
		if nestor.equipped_items[i].a_class == EquipmentData.ArmorClasses.HEAVY:
			nestor.unequip(i)

func z_nestor_confession():
	await push("nestor", "Come here, boy.")
	await push("player", "Yes?")
	await push("nestor", "I've been thinking about retiring. Traveling with you, I've got hold of enough gold to live out my years in comfort—so why cut them short?")
	await push("player", "What happened to the survivor of a hundred battles? The slayer of a hundred men? The bearer of a hundred scars?")
	await push("nestor", "I'm getting slower, boy. The difference between a scar and a mortal wound is a fraction of a second, and that fraction is getting smaller all the time.")
	await push("player", "We'll miss you.")
	await push("nestor", "No, you won't.")
	await push("player", "Pardon?")
	await push("nestor", "I said I was thinking about retiring; I called you over to tell you I'd decided against it. Let's see how many more scars I can rack up, eh?")
	await push("player", "Nestor...")

func z_test_event():
	await push("none", "test_event")

func z_test_event_generic_a():
	await push("none", "test_event_generic_a")

func z_test_event_high_priority():
	await push("none", "test_event_high_priority A")
	await push("none", "test_event_high_priority B")
	await push("none", "test_event_high_priority C")
	await push("none", "test_event_high_priority D")
	await push("none", "test_event_high_priority E")
	await push("none", "test_event_high_priority F")
	await push("none", "test_event_high_priority G")
	await push("none", "test_event_high_priority H")
	await push("none", "test_event_high_priority I")
	await push("none", "test_event_high_priority J")
	await push("none", "test_event_high_priority K")
	await push("none", "test_event_high_priority L")
	await push("none", "test_event_high_priority M")
	await push("none", "test_event_high_priority N")

func z_test_event_repeatable():
	await push("none", "test_event_repeatable")

func z_test_event_super_high_priority():
	await push("none", "WARP NINE ENGAGED")

### LOCATION EVENTS BEYOND THIS POINT

func zz_nameless_ruin_entry():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "Scraps of tapestries line the walls. Rusted armors guard the halls. Hundred-seater banquet tables lay buried under collapsed ceilings.")
	display_sprite(preload("res://img/Enemies/wizened_thing.png"))
	await push("none", "At the back of a great chamber, something glints in the torchlight. A towering mass of flesh shambles into view!")
	await push_choice(["Attack", "Retreat"])
	if choice == 0:
		await push("none", "You ready your weapon!")
	elif choice == 1:
		await push("none", "You retreat. The monster doesn't pursue.")
		next_scene_type = AlParty.Scenes.MAP

func zz_where_the_goat_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "Deep in the forest, you enter an eerie clearing. In the centre, a lone tree stands tall over a sea of bones. The monstrous serpent coiled around it unwinds itself and attacks!")

func zz_cauldron_pass_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "An ogre is squatted over in the middle of the road, stirring a massive pot with a club. Something shines in the stew: a gold tooth!")
	await push("none", "But you have no time to dwell on the implications: with a roar, the ogre raises the club over his head and attacks!")

func zz_dreadful_crevice_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "The valley grows narrower, the cobwebs thicker, the spiders more plentiful underfoot... At its end, you meet their source!")
	
func zz_mt_woe_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "A winged fiend perches atop the peak! Grinning like a lunatic and roaring like a beast, it surges forth!")


func zz_lions_den_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "Two lions emerge from the cave. One is majestic and the other deprived, but both are out for your blood!")

func zz_newmade_nest_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "PLACEHOLDER")

func zz_pleistocene_vestige_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "PLACEHOLDER")

func zz_ravaged_hall_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "What happened at this table: a feast, a battle, both? Only the centaurs know, and though one approaches you now, it isn't to tell the tale!")

func zz_bacchus_grove_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "PLACEHOLDER")

func zz_abandoned_court_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "PLACEHOLDER")

func zz_bridge_prebattle():
	next_scene_type = AlParty.Scenes.BATTLE
	await push("none", "As you pass the crest of the bridge, a bony green hand appears on the parapet. The rest of the troll quickly follows.")

func zz_sacred_glade_prebattle():
	await push("none", "Deep in the woods, you stumble into an untouched glade. The air is clean and the trees are unmarked—but the grass is freshly grazed!")
	# if the player has any blocks_unicorn() party members, return to map
	if AlParty.party_data.unicorn_blocked():
		next_scene_type = AlParty.Scenes.MAP
		await push("none", "...But no beast comes forth to challenge the party. An hour later, you give up and depart.")
		return	
	else:
		await push("none", "A unicorn stalks out of the trees and canters over to you with intrinsic grace. You sit down; it lays its head in your lap.")
		await push_choice(["Kill it", "Don't"])
		if choice == 0:
			AlParty.sin += 5
			next_scene_data = preload("res://data/formations/f_unicorn_weak.tres")
			return
		else:
			await push("none", "After a time, it goes to the center of the clearing and faces you.")
			await push_choice(["Fight", "Don't"])
			if choice == 0:
				AlParty.sin += 1
				return
			else:
				AlParty.lair_clear_statuses["sacred_glade"] = true
				next_scene_type = AlParty.Scenes.MAP
				await push("none", "The unicorn's horn catches the light as it departs.")
				# bless party member 1
				await push("none", "%s's M.DEF increased by 5." % AlParty.party_data.heroes[0].c_name)
				AlParty.party_data.heroes[0].mdef_m += 5
				
				if AlParty.party_data.heroes.size() > 1:
					await push("none", "%s's M.DEF increased by 5." % AlParty.party_data.heroes[1].c_name)
					AlParty.party_data.heroes[1].mdef_m += 5
				
				if AlParty.party_data.heroes.size() > 2:
					await push("none", "%s's M.DEF increased by 5." % AlParty.party_data.heroes[2].c_name)
					AlParty.party_data.heroes[2].mdef_m += 5
				
				if AlParty.party_data.heroes.size() > 3:
					await push("none", "%s's M.DEF increased by 5." % AlParty.party_data.heroes[3].c_name)
					AlParty.party_data.heroes[3].mdef_m += 5
				
				return
	
	# otherwise,

func zz_sleepy_hollow_prebattle():
	await push("none", "The streets of the town are silent and empty. Through the mist, you see the figure of a man on horseback...")
	await push("none", "No, wait: that isn't a man at all!")
	
