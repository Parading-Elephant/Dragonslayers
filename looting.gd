extends Control
signal finished

var heroes := AlParty.party_data.heroes
var gold_reward : int
var gold_remaining : int
var items : Array[ItemData]
var lair : LairData = preload("res://data/lairs/test_lair_ogre.tres")
var xp

var your_gold := AlParty.party_data.gold
#var gold_gained := 2500
var your_fame := AlParty.fame
var fame_gained : int

var item_label_template = preload("res://item_label_template.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	Transition.fade_into_scene()
	Bgm.change_theme("looting")
	finished.connect(AlParty.on_looting_end)
	
	initialize()
	
	%SkillLabelTemplate.duplicate()
	
	for i in heroes.size():
		var hero_portrait = %PortraitVB.get_child(i)
		
		hero_portrait.texture = heroes[i].portrait
		hero_portrait.show()
	
	# party members take their shares
	for i in heroes.size():
		# skip player
		if i == 0:
			continue
		
		var hero := heroes[i]
		var portrait : TextureRect = %PortraitVB.get_child(i)
		var bubble : TextureRect = %SpeechBubbles.get_child(i)
		var share_percent := hero.share
		var share_flat := gold_reward * share_percent
		var new_gold_amount := gold_remaining - share_flat
		var gold_tween_time := 1.0 + hero.share * 6
		
		bubble.get_child(0).text = hero.loot_quotes.pick_random()
		
		await get_tree().create_timer(0.5).timeout
		
		advance_portrait(i)
		await get_tree().create_timer(0.125).timeout
		bubble.show()
		create_tween().tween_property(self, "gold_remaining", new_gold_amount, gold_tween_time)
		Sfx.play_sound("coin")
		await get_tree().create_timer(gold_tween_time + 0.2).timeout
		Sfx.stop()
		bubble.hide()
		retreat_portrait(i)
		await get_tree().create_timer(0.125).timeout
	
	await get_tree().create_timer(0.5).timeout

	AlParty.party_data.gold += gold_remaining
	create_tween().tween_property(self, "your_gold", your_gold + gold_remaining, 2.0)
	create_tween().tween_property(self, "gold_remaining", 0, 2.0)
	Sfx.play_sound("coin_player")
	await get_tree().create_timer(3.0).timeout
	Sfx.stop()

	AlParty.fame += fame_gained
	create_tween().tween_property(self, "your_fame", your_fame + fame_gained, 2.0)
	create_tween().tween_property(self, "fame_gained", 0, 2.0)
	await get_tree().create_timer(3.0).timeout
	
	for i in items.size():
		var item = items[i]
		
		AlParty.inventory.append(item)
		
		var label = item_label_template.instantiate()
		
		label.initialize(item)
		
		%ItemLabelContainer.add_child(label)
		Sfx.play_sound("looting_item_appear")
		
		await get_tree().create_timer(1.0).timeout
	
	# distribute xp and check for levels
	for i in heroes.size():
		var hero : HeroData = heroes[i]
		# award xp
		hero.xp += xp
		
		# if hero has enough xp to level up:
		if hero.can_level_up():
			
			# save old stats
			var old_hero_stats := OldStatData.new(hero)
			var learned_skills : Array[SkillData] = []
			var current_hero_level = hero.level
			
			# while the hero has enough exp to level up:
			while hero.can_level_up():
				hero.level_up()
				if hero.skill_learn_list.has(hero.level):
					learned_skills.append(hero.skill_learn_list[hero.level])
			
			%LevelUpPanel.build(old_hero_stats, hero, learned_skills)
			%LevelUpPanel.set_focus_mode(Control.FOCUS_ALL)
			%LevelUpHeaderLabel.text = "%s leveled up!" % hero.c_name
			%LevelUpHeaderPanel.show()
			%LevelUpPanel.show()
			%LevelUpPanel.grab_focus()
			Sfx.play_sound("valid_selection")
			advance_portrait(i)
			await %LevelUpPanel.closed
			retreat_portrait(i)
			await get_tree().create_timer(0.2).timeout
	for hero in heroes:
		hero.battle_count += 1
		if AlParty.event_flags.joe_stage == AlParty.event_flags.JoeStages.INITIAL && hero.id == "joe" && hero.battle_count >= 2:
			AlParty.event_flags.joe_stage = AlParty.event_flags.JoeStages.EVENT_WAITING
	
	AlParty.lairs_cleared += 1
	
	# give recruitable characters half exp
	for hero in AlParty.character_dictionary.values():
 
		if AlParty.patron_dictionary[hero.id].fame_req_met() && !AlParty.party_data.includes(hero.id):
			hero.xp += roundi(xp / 2)
			while hero.can_level_up():
				hero.level_up()
	
	# unlock locations, if any
	for location in lair.locations_unlocked:
		AlParty.location_known_statuses[location.id] = true
	
	finished.emit()

func initialize(l : LairData = AlParty.lair_to_load):
	lair = l
	gold_reward = l.gold
	gold_remaining = gold_reward
	items = l.items
	fame_gained = l.fame
	xp = l.xp
	
	for i in heroes.size():
		%PortraitVB.get_child(i).show()
		if i != 0:
			pass
			%PortraitVB.get_child(i).get_child(0).text = heroes[i].share_as_string()
	
	%GoldFoundLabel.text = "%s G" % gold_reward

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	%GoldRemainingLabel.text = "%s G" % gold_remaining
	%YourGold.text = "%s G" % your_gold
	%GoldGained.text = "%s G" % gold_remaining
	%FameGained.text = "%s    " % fame_gained
	%YourFame.text = "%s    " % your_fame


func _on_level_up_panel_gui_input(_event):
	# if player pressed ACCEPT or CANCEL, close panel and open next
	if Input.is_action_just_pressed("ui_accept") || Input.is_action_just_pressed("ui_cancel"):
		%LevelUpPanel.close()
		%LevelUpHeaderPanel.hide()

func advance_portrait(index : int):
	var portrait = %PortraitVB.get_child(index)
	create_tween().tween_property(portrait, "position", (portrait.position + Vector2(25, 0)), 0.125)

func retreat_portrait(index : int):
	var portrait = %PortraitVB.get_child(index)
	create_tween().tween_property(portrait, "position", (portrait.position - Vector2(25, 0)), 0.125)
