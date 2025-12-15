extends VBoxContainer

var si_template := preload("res://status_icon_template.tscn")

func update_name(charname : String):
	%NameLabel.text = charname

func update_status(status : String):
	%StatusLabel.text = status

func update_hp(hp):
	%HPValueLabel.text = str(hp)

# Called when the node enters the scene tree for the first time.
func _ready():
	update_name("Enemy")
	update_hp(300)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func update_state_bar(states : Array[State]):
	var state_bar = %StateBar
	
	for child in state_bar.get_children():
		state_bar.remove_child(child)
		child.queue_free()
	
	for state in states:
		if !state.is_hidden || AlParty.show_hidden_status_icons:
			var new_state_icon = si_template.instantiate()
			new_state_icon.initialize(state)
			state_bar.add_child(new_state_icon)
			new_state_icon.show()
			
			if state.is_hidden:
				new_state_icon.self_modulate = Color(Color.WHITE, 0.5)
