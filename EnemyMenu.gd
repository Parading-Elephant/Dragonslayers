extends ItemListCustom

enum Sides { HEROES, MONSTERS }

var corresponding_formation_indexes = []
var targeted_side : Sides

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function 

func reset():
	corresponding_formation_indexes = []

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
