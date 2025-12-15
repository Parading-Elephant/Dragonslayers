extends Resource
class_name AilmentMultiplierSet

enum Ailments { NONE, BLEED, POISON, STUN, SLEEP, PARALYSIS, BLIND, FEAR, RAGE, DEATH, WOUND, CURSE, PETRIFY}

@export var none = 1.0
@export var bleed = 1.0
@export var poison = 1.0
@export var stun = 1.0
@export var sleep = 1.0
@export var paralysis = 1.0
@export var blind = 1.0
@export var fear = 1.0
@export var rage = 1.0
@export var death = 1.0
@export var wound = 1.0
@export var curse = 1.0
@export var petrify = 1.0

static func ailment_names():
	return {Ailments.NONE: "none", Ailments.BLEED: "bleed", Ailments.POISON: "poison", Ailments.STUN: "stun",
		Ailments.SLEEP: "sleep", Ailments.PARALYSIS: "paralysis", Ailments.BLIND: "blind", Ailments.FEAR: "fear",
		Ailments.RAGE: "rage", Ailments.DEATH: "death", Ailments.WOUND : "wound", Ailments.PETRIFY : "petrify"}

func _init(nn := 1.0, psn := 1.0, bld := 1.0, stn := 1.0, slp := 1.0, par := 1.0, bln := 1.0, fea := 1.0, rag := 1.0, dth := 1.0, wnd := 1.0, crs := 1.0, ptr := 1.0):
	none = nn
	poison = psn
	bleed = bld
	stun = stn
	sleep = slp
	paralysis = par
	blind = bln
	fear = fea
	rage = rag
	death = dth
	wound = wnd
	curse = crs
	petrify = ptr

func get_mult(a : Ailments) -> float:
	var dict := {Ailments.NONE: none, Ailments.BLEED: bleed, Ailments.POISON: poison, Ailments.STUN: stun,
		Ailments.SLEEP: sleep, Ailments.PARALYSIS: paralysis, Ailments.BLIND: blind, Ailments.FEAR: fear,
		Ailments.RAGE: rage, Ailments.DEATH: death, Ailments.WOUND : wound, Ailments.CURSE : curse, Ailments.PETRIFY : petrify}
	
	return dict[a]
	

# combine two elemental resistance sets and take the lower
static func combine(a : AilmentMultiplierSet, b : AilmentMultiplierSet) -> AilmentMultiplierSet:
	var result = AilmentMultiplierSet.new()
	
	result.none = min(a.none, b.none)
	result.bleed = min(a.bleed, b.bleed)
	result.poison = min(a.poison, b.poison)
	result.stun = min(a.stun, b.stun)
	result.sleep = min(a.sleep, b.sleep)
	result.paralysis = min(a.paralysis, b.paralysis)
	result.blind = min(a.blind, b.blind)
	result.fear = min(a.fear, b.fear)
	result.rage = min(a.rage, b.rage)
	result.death = min(a.death, b.death)
	
	return result
