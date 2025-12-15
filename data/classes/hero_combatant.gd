extends Combatant
class_name HeroCombatant

var portrait : Texture2D

func build_from_hero_data(d : HeroData):
	c_name = d.c_name
	portrait = d.portrait
	id = d.id
	
	basic_attack = d.basic_attack.duplicate()
	skills = d.skills.duplicate()
	
	if d.has_monster_abilities:
		for ab in d.monster_abilities:
			skills.append(ab.get_skill())
	
	for e in d.equipped_items:
		if e.has_skills():
			for skill in e.granted_skills:
				skills.append(skill)
		if e.replaces_basic_attack:
			basic_attack = e.custom_basic_attack
	
	level = d.level
	max_hp = d.max_hp
	max_mp = d.max_mp
	
	patk = d.patk
	pdef = d.pdef
	matk = d.matk
	mdef = d.mdef
	aatk = d.aatk
	adef = d.adef
	
	eva = d.eva
	spd = d.spd
	
	phylum = Phylums.HUMAN
	high_damage_variance = d.high_damage_variance
	
	element_damage_multipliers = d.modified_element_resistances().duplicate()
	ailment_hit_multipliers = d.modified_ailment_resistances().duplicate()
	
	gender = d.gender
	
	for itm in d.equipped_items:
		if itm.has_innate_states():
			for state_data in itm.innate_states:
				add_state(State.new(state_data))

func _init(d : HeroData, p : int):
	build_from_hero_data(d)
	place = p

func _ready():
	super._ready()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
