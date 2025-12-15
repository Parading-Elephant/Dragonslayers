extends Node2D

signal popup_band_expired

var popup_band_t = preload("res://scenes/ui_components/popup_band.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	z_index = 1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func draw_popup_band(text : String, duration : float = 1.5, vertical_offset := 0) -> void:
	var popup_band = popup_band_t.instantiate()
	#popup_band.z_index = 1
	popup_band.initialize(text, duration, vertical_offset)
	add_child(popup_band)
	await get_tree().create_timer(duration).timeout
	popup_band_expired.emit()

func preset_popup_band_neg() -> void:
	draw_popup_band("Not enough gold!")
