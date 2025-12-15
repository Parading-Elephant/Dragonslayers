extends Panel

var label_text
var kill_timer_duration

@onready var label = $Label
@onready var kill_timer = $KillTimer


# Called when the node enters the scene tree for the first time.
func _ready():
	label.text = label_text
	kill_timer.wait_time = kill_timer_duration
	kill_timer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func initialize(text : String, duration : float = 2.0, vertical_offset := 0) -> void:
	label_text = text
	kill_timer_duration = duration
	position.y += vertical_offset
	return

func _on_kill_timer_timeout():
	self.hide()
	self.queue_free()
