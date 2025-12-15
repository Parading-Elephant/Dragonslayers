extends Sprite2D
signal animation_complete

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func play_skill_effect_animation(animation_name : String):
	%EffectAnimations.show()
	%EffectAnimations.play(animation_name)
	
	await %EffectAnimations.animation_looped
	print("Animation finished")
	%EffectAnimations.stop()
	%EffectAnimations.hide()
	animation_complete.emit()

func self_damage():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("damage_flicker")

func do_death_animation():
	%Fade.play("fade_out")
	await %Fade.animation_finished
	hide()

func play_healing_animation():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("healing")

func play_bad_effect_animation():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("bad_effect")

func play_good_effect_animation():
	%AnimationPlayer.stop()
	%AnimationPlayer.play("good_effect")

func fade_in():
	%Fade.stop()
	%Fade.play("fade_in")
