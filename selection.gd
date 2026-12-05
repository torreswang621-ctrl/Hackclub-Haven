extends Control

@onready var back_button = $BackButton

@onready var buttons = [
	$PlayButton,
	$PlayButton2,
	$PlayButton3,
	$PlayButton4,
	$PlayButton5,
	$PlayButton10,
	$PlayButton20,
	$PlayButton30,
	$PlayButton40,
	$PlayButton99,
	$PlayButton999,
]

# Phase each button represents, in the same order as `buttons`
const PHASES = [1, 2, 3, 4, 5, 10, 20, 30, 40, 99, 999]

func _ready():
	back_button.pressed.connect(_on_back_pressed)

	for i in range(buttons.size()):
		var phase: int = PHASES[i]
		var button = buttons[i]

		# Disable phases that haven't been unlocked
		button.disabled = not (phase in Global.phases_visited)

		# Connect each button to its own phase
		button.pressed.connect(start_game.bind(phase))

func _on_back_pressed():
	get_tree().change_scene_to_file("res://mainmenu.tscn")

func start_game(phase: int):
	if not (phase in Global.phases_visited):
		return

	Global.phase = phase
	if phase == 5:
		get_tree().change_scene_to_file("res://closing.tscn")
	elif phase == 99:
		get_tree().change_scene_to_file("res://secret.tscn")
	elif phase == 999:
		get_tree().change_scene_to_file("res://secret2.tscn")
	else:
		get_tree().change_scene_to_file("res://main.tscn")
