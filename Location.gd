extends Control
class_name Location
signal focus_entered_c(l : Location)
signal pressed_c(l : Location)

enum LocationTypes { OTHER, TOWN, LAIR }

@export var c_name : String
@export var _is_known : bool
@export var selectable := true
#@export var location_type : LocationTypes
@export var location_data : LocationData

#@export var coordinates : Vector2i

func get_type():
	if location_data is LairData:
		return LocationTypes.LAIR
	elif location_data is TownData:
		return LocationTypes.TOWN
	else:
		return LocationTypes.OTHER

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func _enter_tree():
	# if lair, set textures based on clear status
	pass
	

func make_known():
	self.show()
	_is_known = true
	%Area2D.set_collision_layer(1)

func make_unknown():
	self.hide()
	_is_known = false
	%Area2D.set_collision_layer(0)

func _on_focus_entered():
	focus_entered_c.emit(self)

func _on_pressed():
	pressed_c.emit(self)

func is_cleared():
	if get_type() != LocationTypes.LAIR:
		print("Trying to get clear status of non-lair location")
		return false
	#else:
		#return location_data.is_cleared
	else:
		return AlParty.lair_clear_statuses[location_data.id]
