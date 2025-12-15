extends Panel

var si_template := preload("res://status_icon_template.tscn")
var position_offset_while_acting = -25 #px
var offset_animation_length = 0.25 #sec
var portrait_set := false

func update_name(c_name : String):
	%NameLabel.text = c_name

func update_level(status : String):
	%LevelLabel.text = status

func update_hp(current : int, max : int):
	%HPBar.value = current
	%HPBar.max_value = max
	%HPLabel.text = str(current)

func update_mp(current : int, max : int):
	# hack to make the bar display as empty if max MP = 0
	if max == 0:
		max = 1
	
	%MPBar.max_value = max
	%MPBar.value = current
	
	%MPLabel.text = str(current)

func update_filter(show : bool):
	if(show):
		%PortraitFilter.show()
	else:
		%PortraitFilter.hide()

func update_state_bar(states : Array[State]):
	var state_bar = %StateBar
	
	for child in state_bar.get_children():
		state_bar.remove_child(child)
		child.queue_free()
	
	for state in states:
		var new_state_icon = si_template.instantiate()
		new_state_icon.initialize(state)
		state_bar.add_child(new_state_icon)
		new_state_icon.show()

func update(h : HeroCombatant):
	if(!portrait_set):
		%Portrait.texture = h.portrait
		portrait_set = true
	update_name(h.c_name)
	update_level("Lv. %s" % h.level)
	update_hp(h.hp, h.max_hp)
	update_mp(h.mp, h.max_mp)
	update_state_bar(h.States)
	update_filter(h.is_dead)

func play_damage_animation():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("damage")

func play_healing_animation():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("healing")

func play_bad_effect_animation():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("bad_effect")

func play_good_effect_animation():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("good_effect")

func on_action_begin():
	var tween = create_tween()
	tween.tween_property(self, "position", Vector2(position.x, position.y + position_offset_while_acting), offset_animation_length)

func on_action_end():
	var tween = create_tween()
	tween.tween_property(self, "position", Vector2(position.x, position.y - position_offset_while_acting), offset_animation_length)

# Called when the node enters the scene tree for the first time.
func _ready():
	update_name("Ragnar")
	update_level("Lv. 1")
	update_hp(900, 900)
	update_mp(300, 3000)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass
