extends Resource
class_name StateData

enum Types { NONE, BUFF, DEBUFF, AILMENT }

@export var c_name : String
@export var id : String
@export var is_indefinite : bool
@export var base_turns : int
@export var type : Types = Types.NONE
@export var ailment_subtype := AilmentMultiplierSet.Ailments.NONE
@export var icon : Texture2D = preload("res://img/icons/states/poison.png")
@export var is_hidden := false
@export var hide_duration := false

@export var ends_on_death := true
@export var ends_on_damage_taken := false
@export var ends_on_action_taken := false
@export var stackable := false
@export var irremovable := false # prevents removal by StateRemovalEffects

@export var modifies_stats := false
@export var prevents_action := false
@export var prevents_targeting_enemies := false
@export var prevents_targeting_allies := false
@export var blocks_buffs := false
@export var flat_damage_at_end_of_turn := false
@export var percentile_damage_at_end_of_turn := false
@export var flat_healing_at_end_of_turn := false
@export var percentile_healing_at_end_of_turn := false
@export var prevents_healing := false #NYI
@export var reduces_priority := false #NYI
@export var prevents_skill_use := false #NYI
@export var prevents_item_use := false #NYI
@export var triggers_effect := false
@export var is_defeated := false

@export var required_allies_with_same_state : int = 0 #includes self

@export var magnitude := 0

@export_category("Stat Mods")
@export var outgoing_pdmg_mod := 1.0
@export var incoming_pdmg_mod := 1.0
@export var outgoing_mdmg_mod := 1.0
@export var incoming_mdmg_mod := 1.0
@export var spd_mod := 1.0

@export var patk_mod: float = 0
@export var pdef_mod: float = 0
@export var matk_mod: float = 0
@export var mdef_mod: float = 0

@export var hit_mod := 0
@export var eva_mod := 0
@export var a_eva_mod := 0

@export var outgoing_healing_mod := 1.0
@export var incoming_healing_mod := 1.0

@export var outgoing_elemental_multipliers : ElementMultiplierSet = null
@export var incoming_elemental_multipliers : ElementMultiplierSet = null

@export_category("Triggered Effect")
enum EffectTriggerTypes { END_OF_TURN, ACTION_TAKEN, ATTACKED }
@export var effect_trigger := EffectTriggerTypes.END_OF_TURN
@export var effect : EffectData

@export var skill_triggered_on_turn_end : SkillData = null
@export var skill_triggered_on_expiry : SkillData =  null
