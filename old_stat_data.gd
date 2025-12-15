extends Resource
class_name OldStatData

var level
var max_hp
var max_mp
var patk
var pdef
var matk
var mdef
var spd

func _init(d : HeroData):
	level = d.level
	max_hp = d.max_hp
	max_mp = d.max_mp
	patk = d.patk
	pdef = d.pdef
	matk = d.matk
	mdef = d.mdef
	spd  = d.spd
	
	
	
