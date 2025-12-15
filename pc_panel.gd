extends Panel
signal animation_complete

@onready var portrait = %Portrait
@onready var state_bar = %StateBar

var petrify_material := preload("res://materials/petrify_material.tres")


var si_template := preload("res://status_icon_template.tscn")
var position_offset_while_acting = -25 #px
var offset_animation_length = 0.125 #sec
var portrait_set := false
var petrify_filter_on := false

func update_name(_c_name : String):
	#%NameLabel.text = c_name
	pass

func update_level(status : String):
	%LevelLabel.text = status

func update_hp(current : int, maximum : int):
	%HPBar.value = current
	%HPBar.max_value = maximum
	%HPLabel.text = str(current)

func update_mp(current : int, maximum : int):
	# hack to make the bar display as empty if max MP = 0
	if maximum == 0:
		maximum = 1
	
	%MPBar.max_value = maximum
	%MPBar.value = current
	
	%MPLabel.text = str(current)

func update_filter(display : bool):
	if(display):
		%PortraitFilter.show()
	else:
		%PortraitFilter.hide()

func update_state_bar(states : Array[State]):
	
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
				new_state_icon.self_modulate = Color(new_state_icon.self_modulate, 0.5)

func remove_state_icon(state : State):
	# TODO: add support for shatter animation once implemented
	for icon in state_bar.get_children():
		if icon.id == state.id:
			icon.fade()

func add_state_icon(state : State):
	var new_state_icon = si_template.instantiate()
	new_state_icon.initialize(state)
	state_bar.add_child(new_state_icon)
	new_state_icon.show()
	
	if state.is_hidden:
		new_state_icon.self_modulate = Color(new_state_icon.self_modulate, 0.5)

func update(h : HeroCombatant):
	if(!portrait_set):
		%Portrait.texture = h.portrait
		portrait_set = true
	#update_name(h.c_name)
	update_level("Lv. %s" % h.level)
	update_hp(h.hp, h.max_hp)
	update_mp(h.mp, h.max_mp)
	update_state_bar(h.States)
	update_filter(h.is_dead)
	
	if h.has_state("petrified"):
		petrify_filter_on = true
		portrait.material = petrify_material
	else:
		portrait.material = null

func play_skill_effect_animation(animation_name : String):
	%EffectAnimations.show()
	print("Playing %s" % animation_name)
	%EffectAnimations.play(animation_name)
	
	await %EffectAnimations.animation_looped
	%EffectAnimations.stop()
	%EffectAnimations.hide()
	animation_complete.emit()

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
