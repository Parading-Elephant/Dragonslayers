extends Resource
class_name ElementMultiplierSet

enum Elements { NONE, FORCE, FIRE, ICE, LIGHTNING, DARK, HOLY}

@export var none = 1.0
@export var force = 1.0
@export var fire = 1.0
@export var ice = 1.0
@export var lightning = 1.0
@export var dark = 1.0
@export var holy = 1.0

static func element_names() -> Dictionary:
	return {Elements.NONE : "None", Elements.FORCE : "Force", Elements.FIRE : "Fire",
		Elements.ICE : "Ice", Elements.LIGHTNING : "Lightning", Elements.DARK : "Dark", Elements.HOLY : "Holy"}

func _init(nn := 1.0, frc := 1.0, fre := 1.0, ic := 1.0, lig := 1.0, drk := 1.0, hly := 1.0):
	none = nn
	force = frc
	fire = fre
	ice = ic
	lightning = lig
	dark = drk
	holy = hly

# combine two elemental resistance sets and take the lower
static func combine(a : ElementMultiplierSet, b : ElementMultiplierSet) -> ElementMultiplierSet:
	var result = ElementMultiplierSet.new()
	
	result.none = min(a.none, b.none)
	result.force = min(a.force, b.force)
	result.fire = min(a.fire, b.fire)
	result.ice = min(a.ice, b.ice)
	result.lightning = min(a.lightning, b.lightning)
	result.dark = min(a.dark, b.dark)
	result.holy = min(a.holy, b.holy)
	
	return result

func get_mult(e : Elements) -> float:
	var dict := {Elements.NONE : none, Elements.FORCE : force, Elements.FIRE : fire, Elements.ICE : ice, Elements.LIGHTNING : lightning,
		Elements.DARK : dark, Elements.HOLY : holy}
	
	return dict[e]
