extends AudioStreamPlayer

var _dict : Dictionary = {"id" : "filepath",
	"battle_event" : "res://bgm/tsukamaero.mp3",
	"battle_lair" : "res://bgm/hadou.mp3",
	"game_over" : "res://bgm/single010b.mp3",
	"looting" : "res://bgm/single021.mp3",
	"map" : "res://bgm/kanahetamahe.mp3",
	"town" : "res://bgm/sweet_vermouth.mp3",
	"event_comic" : "res://bgm/event_comic.mp3",
	"event_eerie" : "res://bgm/event_eerie.mp3",
	"event_holy" : "res://bgm/event_holy.mp3",
	"event_menacing" : "res://bgm/event_menacing.mp3",
	"event_pivotal" : "res://bgm/event_pivotal.mp3",
	"event_sad" : "res://bgm/event_sad.mp3",
	"event_tense" : "res://bgm/event_tense.mp3",
	"event_trick" : "res://bgm/event_trick.mp3",
	"event_villain" : "res://bgm/event_villain.mp3",
	"event_weird" : "res://bgm/event_weird.mp3",
}

# Called when the node enters the scene tree for the first time.
func _ready():
	finished.connect(on_song_finished)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func change_theme(song_id : String, play_immediately := true):
	if song_id == "none" || song_id == "":
		stop()
		return
	
	stream = load(_dict[song_id])
	play()
	return

func on_song_finished():
	play()

func has(song_id : String) -> bool:
	return _dict.has(song_id)
