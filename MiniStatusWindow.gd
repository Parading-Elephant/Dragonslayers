extends Panel

var h : HeroData

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func update():
	%Name.text = h.c_name
	%Level.text = "Lv. %s" % h.level
	
	%MHP.text = "HP: %s" % h.max_hp
	%MMP.text = "MP: %s" % h.max_mp
	%SPD.text = "SPD: %s" % h.spd
	%EVA.text = "EVA: %s" % h.eva
	%PATK.text = "P.ATK: %s" % h.patk
	%PDEF.text = "P.DEF: %s" % h.pdef
	%MATK.text = "M.ATK: %s" % h.matk
	%MDEF.text = "M.DEF: %s" % h.mdef
