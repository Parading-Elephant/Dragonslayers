extends AnimatedSprite2D
signal event_popup_finished

@onready var event_popup = %EventPopup
@onready var animation_player = $EventPopup/AnimationPlayer


# Called when the node enters the scene tree for the first time.
func _ready():
	event_popup.hide()

func play_event_popup():
	event_popup.show()
	animation_player.play("event_popup")
	await animation_player.animation_finished
	event_popup_finished.emit()
