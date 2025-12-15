extends Combatant
class_name EnemyCombatant

#var uses_new_ai_script : bool
var ai_script : AIScript
#var threshold_skills : Dictionary
#var threshold_skill_used : Array[bool]
#var revenge_skill : SkillData
#var revenge_skill_used := false

var skill_picked_last_round := -1

var ordered_script : Array[AIStep]
var script_step := -1

var xp : int
var gold : int

var sprite : Texture

func build_from_enemy_data(d : EnemyData):
	c_name = d.c_name
	id = d.id
	
#	uses_new_ai_script = d.uses_new_ai_script
	ai_script = d.ai_script.duplicate()
#	basic_attack = d.basic_attack
#	skills = d.skills
#	threshold_skills = d.threshold_skills
#	for _i in threshold_skills.size():
#		threshold_skill_used.append(false)
#	if d.revenge_skill:
#		revenge_skill = d.revenge_skill
	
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
	
	phylum = d.phylum
	element_damage_multipliers = d.element_resistances
	ailment_hit_multipliers = d.ailment_resistances
	death_effect = d.death_effect
	
	xp = d.xp
	gold = d.gold
	
	sprite = d.sprite
	
	high_damage_variance = false
	
	gender = HeroData.Genders.NEUTRAL
	
	for state_data in d.innate_states:
		add_state(State.new(state_data))

func _init(d : EnemyData, p : int):
	build_from_enemy_data(d)
	place = p

# Called when the node enters the scene tree for the first time.
func _ready():
	super._ready()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
