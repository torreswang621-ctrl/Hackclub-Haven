extends AudioStreamPlayer

@export var music_1: AudioStream
@export var music_2: AudioStream
@export var music_3: AudioStream

var current_track = 0

func _ready():
	finished.connect(_on_music_finished)
	play_next()

func play_next():
	if current_track == 0:
		if Global.phase < 10 or Global.phase > 50:
			stream = music_1
			volume_db = 12.04   # 4x linear gain
			current_track = 1
		else:
			stream = music_3
			volume_db = 12.04   # 4x linear gain
			current_track = 1
	else:
		stream = music_2
		volume_db = 0.0     # normal
		current_track = 0

	play()



func _on_music_finished():
	play_next()
