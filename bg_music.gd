extends AudioStreamPlayer

@export var music_1: AudioStream
@export var music_2: AudioStream

var current_track = 0

func _ready():
	finished.connect(_on_music_finished)
	play_next()

func play_next():
	if current_track == 0:
		stream = music_1
		current_track = 1
	else:
		stream = music_2
		current_track = 0

	play()

func _on_music_finished():
	play_next()
