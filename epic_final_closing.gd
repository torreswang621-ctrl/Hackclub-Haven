
extends Control

@onready var backgrounds: Array[Texture2D] = [
	preload("res://_Bgs/talk.png"),
	preload("res://_Bgs/end.png"),
	preload("res://_Bgs/kill1.png"),
	preload("res://_Bgs/kill2.png"),
	preload("res://_Bgs/seal1.png"),
	preload("res://_Bgs/seal2.png"),
	preload("res://_Bgs/seal3.png"),
	preload("res://_Bgs/wake1.png"),
	preload("res://_Bgs/wake2.png"),
]
@onready var background = $Background
@onready var dialogue_box = $DialogueBox
@onready var dialogue_text = $DialogueBox/DialogueText
@onready var screen_fade = $ScreenFade
@onready var button_1 = $Button1
@onready var button_2 = $Button2
@export var opening_image_1: Texture2D
var first_dialogue = []
var offer = true
var current_index: int = 0

func _ready():
	if Global.phase == 10:
		first_dialogue = [
			"How have you been freed?",
			"You need to go back where you came from and be resealed.",
			"You don't deserve this mountain."
		]
	else:
		first_dialogue = [
			"Thank you for waking me up from my sleep.",
			"Wait, I sense a disturbance in this world.",
			"Is the snow god freed?",
			"Young Traveler, will you help me seal the god back where he belongs?"
		]
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialogue_box.hide()
	dialogue_box.modulate.a = 0.0
	screen_fade.color = Color.BLACK
	screen_fade.show()
	button_1.pressed.connect(_on_button1_pressed)
	button_2.pressed.connect(_on_button2_pressed)
	button_1.hide()
	button_2.hide()
	await play_opening()

func play_opening():
	await set_background(7)
	await get_tree().create_timer(2.0).timeout
	await set_background(8)
	await get_tree().create_timer(2.0).timeout
	await set_background(0)
	await get_tree().create_timer(2.0).timeout
	dialogue_box.show()

	for line in first_dialogue:
		await show_dialogue(line)

	await fade_dialogue(0.0, 0.5)
	if Global.phase == 40:
		sealing()
	else:
		button_1.show()
		button_2.show()
func play_part_two():
	button_1.hide()
	button_2.hide()
	for line in first_dialogue:
		await show_dialogue(line)
	await fade_dialogue(0.0, 0.5)
	if offer == true:
		await sealing()
	else:
		await death()
	end_scene()

func show_dialogue(message: String):
	await fade_dialogue(0.0, 0.5)
	dialogue_text.text = message
	dialogue_text.visible_characters = -1
	await fade_dialogue(1.0, 0.5)
	await get_tree().create_timer(3.0).timeout

func fade_screen(target: float, duration: float):
	var tween = create_tween()
	tween.tween_property(screen_fade, "color:a", target, duration)
	await tween.finished

func fade_dialogue(target: float, duration: float):
	var tween = create_tween()
	tween.tween_property(dialogue_box, "modulate:a", target, duration)
	await tween.finished
	
func end_scene():
	await fade_screen(1.0, 1.5)
	await set_background(1)
	first_dialogue = [
		"And so the mountain returned to its old state.",
		"The dark god rests at peace once more.",
		"The snow god sealed once more.",
		"Waiting... For another traveller... to bounce back."
	]
	for line in first_dialogue:
		await show_dialogue(line)
	await fade_dialogue(0.0, 0.5)
	await fade_screen(1.0, 1.0)
	get_tree().change_scene_to_file("res://mainmenu.tscn")

func _on_button1_pressed():
	offer = true
	first_dialogue = [
		"Very well, let's seal the god together.",
		"Thank you."
	]
	play_part_two()

func _on_button2_pressed():
	offer = false
	first_dialogue = [
		"If you don't help me, then I shall do it myself.",
		"Goodbye, young traveler."
	]
	play_part_two()
func sealing():
	await set_background(4)
	await get_tree().create_timer(2.0).timeout
	await set_background(5)
	await get_tree().create_timer(2.0).timeout
	await set_background(6)
	await get_tree().create_timer(2.0).timeout
	await end_scene()
func death():
	await set_background(2)
	await get_tree().create_timer(2.0).timeout
	await set_background(3)
	await get_tree().create_timer(2.0).timeout

	await sealing()

func set_background(index: int) -> void:
	if index < 0 or index >= backgrounds.size():
		return

	await fade_screen(1.0, 0.5)

	current_index = index
	background.texture = backgrounds[index]

	await get_tree().process_frame
	await fade_screen(0.0, 0.5)
