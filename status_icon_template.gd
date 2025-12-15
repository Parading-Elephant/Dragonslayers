extends TextureRect

@onready var counter = %Counter
@onready var animator = $Animator

var id : String

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func initialize(state : State):
	texture = state.icon
	id = state.id
	if state.is_indefinite:
		%Counter.hide()
	else:
		%Counter.text = "%s" % state.turns_remaining

func fade():
	animator.play("fade")
	await animator.animation_finished
	queue_free()
