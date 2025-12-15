extends Resource
class_name RumorData

enum Types { LAIR, MONSTER, TREASURE }

@export var c_name : String
@export var type : Types
@export var cost : int
@export var purchased := false
@export_multiline var teaser : String
@export_multiline var info : String
