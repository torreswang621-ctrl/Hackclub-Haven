
extends CanvasLayer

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

@onready var background = $Control/Background
@onready var dialogue_box = $Control/DialogueBox
@onready var dialogue_text = $Control/DialogueBox/DialogueText
@onready var screen_fade = $Control/ScreenFade

var dialogue = []


func _ready():

	# Canvas setup
	layer = 1
	visible = true

	var control = $Control
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	control.visible = true

	# Background setup
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.texture = backgrounds[0]
	background.visible = false
	background.z_index = 0

	# Screen fade setup
	screen_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_fade.color = Color.BLACK
	screen_fade.visible = false
	screen_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_fade.z_index = 5

	# Dialogue box setup
	dialogue_box.show()
	dialogue_box.visible = false
	dialogue_box.position = Vector2(40, 40)
	dialogue_box.size = Vector2(1697, 140)
	dialogue_box.z_index = 10
	dialogue_box.modulate.a = 1.0

	# Dialogue text setup
	dialogue_text.visible = false
	dialogue_text.modulate = Color.WHITE
	dialogue_text.add_theme_color_override("font_color", Color.WHITE)
	dialogue_text.add_theme_font_size_override("font_size", 32)

	# Start with black screen
	screen_fade.modulate = Color.WHITE
	screen_fade.modulate.a = 1.0

	await get_tree().process_frame
	await fade_screen(1.0, 1.0)
	# Reveal the background


	screen_fade.hide()


func start_cutscene(cutscenenum):
	dialogue_box.visible = true
	background.visible = true
	screen_fade.visible = true
	dialogue_text.visible = true
	if cutscenenum == 1:
		print("starting 1")

		dialogue = [
			"I feel something strange happening to me.",
			"What is happening?",
			"I feel a change in my body."
		]

		dialogue_box.show()

		for line in dialogue:
			await show_dialogue(line)

		await fade_dialogue(0.0, 0.7)

		await set_background(8)
		await get_tree().create_timer(2.0).timeout

		await set_background(7)
		await get_tree().create_timer(2.0).timeout
		await fade_screen(1.0, 1.0)

		dialogue = [
			"I MUST STOP THIS SNOW GOD.",
			"HE CURSES THE LAND WITH EVIL.",
			"I WILL MAKE SURE HE NEVER SEES THE LIGHT OF DAY EVER AGAIN."
		]
		for line in dialogue:
			await show_dialogue(line)

		await fade_dialogue(0.0, 0.7)

		await set_background(5)
		await get_tree().create_timer(2.0).timeout

		await set_background(6)
		await get_tree().create_timer(2.0).timeout
		await set_background(1)
		await get_tree().create_timer(2.0).timeout
		dialogue = [
			"As you fall into a deep slumber...",
			"You remember it all.",
			"All the times you have saved the god in the past.",
			"But it was too late.",
			"You lose control of your body and drift off to sleep.",
			"The mountain returns to its silent self and waits to bounce back into life."
		]
		for line in dialogue:
			await show_dialogue(line)

		await fade_dialogue(0.0, 0.7)
		await fade_screen(1.0, 1.0)
		
		dialogue_box.hide()
	elif cutscenenum == 2:

		dialogue = [
			"I feel much more powerful, thank you for freeing me further.",
			"I gave you my blessings, take the power to have snowballs of steel.",
			"You can now break rocks with your snowballs.",
			"However, with great power comes great cost.",
			"You will not be able to throw snowballs as fast now.",
			"There is one seal left.",
			"Venture deeper into the cave and free me at last."
		]

		dialogue_box.show()

		await set_background(4)
		await get_tree().create_timer(2.0).timeout





func show_dialogue(message: String):

	await fade_dialogue(0.0, 0.5)

	dialogue_text.text = message
	dialogue_text.visible_characters = -1

	await fade_dialogue(1.0, 0.5)

	await get_tree().create_timer(3.0).timeout


func set_background(index: int) -> void:

	if index < 0 or index >= backgrounds.size():
		return

	await fade_screen(1.0, 0.5)

	background.texture = backgrounds[index]
	background.show()

	await get_tree().process_frame

	await fade_screen(0.0, 0.5)


func fade_screen(target: float, duration: float):

	var tween = create_tween()

	tween.tween_property(
		screen_fade,
		"modulate:a",
		target,
		duration
	)

	await tween.finished


func fade_dialogue(target: float, duration: float):

	var tween = create_tween()

	tween.tween_property(
		dialogue_box,
		"modulate:a",
		target,
		duration
	)

	await tween.finished


func show_text_until_input(message: String, input_action: StringName = &"ui_accept"):

	dialogue_box.show()
	dialogue_text.visible = true

	await fade_dialogue(0.0, 0.0)

	dialogue_text.text = message
	dialogue_text.visible_characters = -1

	await fade_dialogue(1.0, 0.5)

	var tree = get_tree()

	if tree == null:
		return

	while not Input.is_action_just_pressed(input_action):

		if not is_inside_tree():
			return

		await tree.process_frame

	if not is_inside_tree():
		return

	await fade_dialogue(0.0, 0.5)

	dialogue_box.hide()


func show_text(message: String):

	if dialogue_box.visible:
		return

	dialogue_box.show()
	dialogue_text.visible = true

	await fade_dialogue(0.0, 0.0)

	dialogue_text.text = message
	dialogue_text.visible_characters = -1

	await fade_dialogue(1.0, 0.5)

	await get_tree().create_timer(3.0).timeout

	await fade_dialogue(0.0, 0.5)

	dialogue_box.hide()
