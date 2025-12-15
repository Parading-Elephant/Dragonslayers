extends ScrollContainer
signal cancelled

@onready var vbc = $VBC

## If TRUE: when ui.cancel is pressed, menu will close and emit cancelled()
@export var cancellable := false

## If FALSE: reset to default selection upon closing menu
@export var remember_selection := true

## item selected when menu is first opened
@export var initial_selection := 0

var selection : int

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func select(index : int) -> void:
	pass 

func open() -> void:
	if !remember_selection || !selection:
		select(initial_selection)
	
	grab_focus()
	show()
