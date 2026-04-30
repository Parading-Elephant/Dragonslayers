extends RefCounted
class_name State

var turns_with_state := 0

var c_name : String
var id : String
var is_indefinite : bool
var turns_remaining : int
var type : StateData.Types
var ailment_subtype := AilmentMultiplierSet.Ailments.NONE
var icon : Texture2D
var is_hidden : bool

var ends_on_damage_taken : bool
var ends_on_death : bool
var ends_on_action_taken : bool
var stackable : bool
var irremovable : bool

var modifies_stats : bool
var prevents_action : bool
var prevents_targeting_allies : bool
var prevents_targeting_enemies : bool
var prevents_skill_use : bool
var prevents_item_use : bool
var blocks_buffs : bool
var flat_damage_at_end_of_turn : bool
var percentile_damage_at_end_of_turn : bool
var flat_healing_at_end_of_turn : bool
var percentile_healing_at_end_of_turn : bool
var reduces_priority : bool
var intensity : int
var triggers_effect : bool
var is_defeated : bool
var magnitude : int

var flat_damage : int
var percentile_damage : float

var outgoing_pdmg_mod : float
var incoming_pdmg_mod : float
var outgoing_mdmg_mod : float
var incoming_mdmg_mod : float
var outgoing_healing_mod : float
var incoming_healing_mod : float

var patk_mod : float
var pdef_mod : float
var matk_mod : float
var mdef_mod : float
var spd_mod : float
var hit_mod : int
var eva_mod : int
var a_eva_mod : int
var outgoing_elemental_multipliers : ElementMultiplierSet
var incoming_elemental_multipliers : ElementMultiplierSet

var effect_trigger := StateData.EffectTriggerTypes.END_OF_TURN
var effect : EffectData

var skill_triggered_on_turn_end : SkillData
var skill_triggered_on_expiry : SkillData

var required_allies_with_same_state : int #includes self

func _init(d : StateData, has_custom_duration := false, has_custom_intensity := false, duration := 0, custom_intensity := 0):
	c_name = d.c_name
	id = d.id
	
	is_indefinite = d.is_indefinite
	turns_remaining = d.base_turns
	
	modifies_stats = d.modifies_stats
	ends_on_damage_taken = d.ends_on_damage_taken
	ends_on_death = d.ends_on_death
	ends_on_action_taken = d.ends_on_action_taken
	irremovable = d.irremovable
	
	stackable = d.stackable
	prevents_action = d.prevents_action
	prevents_targeting_allies = d.prevents_targeting_allies
	prevents_targeting_enemies = d.prevents_targeting_enemies
	prevents_item_use = d.prevents_item_use
	prevents_skill_use = d.prevents_skill_use
	blocks_buffs = d.blocks_buffs
	
	flat_damage_at_end_of_turn = d.flat_damage_at_end_of_turn
	percentile_damage_at_end_of_turn = d.percentile_damage_at_end_of_turn
	flat_healing_at_end_of_turn = d.flat_healing_at_end_of_turn
	percentile_healing_at_end_of_turn = d.percentile_healing_at_end_of_turn
	reduces_priority = d.reduces_priority
	triggers_effect = d.triggers_effect
	magnitude = d.magnitude
	is_defeated = d.is_defeated
	
	outgoing_pdmg_mod = d.outgoing_pdmg_mod
	incoming_pdmg_mod = d.incoming_pdmg_mod
	outgoing_mdmg_mod = d.outgoing_mdmg_mod
	incoming_mdmg_mod = d.incoming_mdmg_mod
	
	patk_mod = d.patk_mod
	pdef_mod = d.pdef_mod
	matk_mod = d.matk_mod
	mdef_mod = d.mdef_mod
	spd_mod = d.spd_mod
	hit_mod = d.hit_mod
	eva_mod = d.eva_mod
	a_eva_mod = d.a_eva_mod
	outgoing_healing_mod = d.outgoing_healing_mod
	incoming_healing_mod = d.incoming_healing_mod
	outgoing_elemental_multipliers = d.outgoing_elemental_multipliers
	incoming_elemental_multipliers = d.incoming_elemental_multipliers
	
	icon = d.icon
	is_hidden = d.is_hidden
	
	type = d.type
	ailment_subtype = d.ailment_subtype
	
	skill_triggered_on_turn_end = d.skill_triggered_on_turn_end
	skill_triggered_on_expiry = d.skill_triggered_on_expiry
	
	if has_custom_duration:
		duration = duration
	if has_custom_intensity:
		intensity = custom_intensity
	
	effect_trigger = d.effect_trigger
	effect = d.effect
	
	required_allies_with_same_state = d.required_allies_with_same_state

func is_active(char : Combatant) -> bool:
	var allies
	
	if char is HeroCombatant:
		allies = BattleTracker.heroes
	else:
		allies = BattleTracker.enemies
	
	if required_allies_with_same_state != 0:
		if Utilities.count_members_with_state(allies, id) < required_allies_with_same_state:
			return false
	
	return true
