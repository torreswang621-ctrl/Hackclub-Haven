extends CharacterBody2D
var current_snow_cd_time = 5
var snowball_cd = 0
var SPEED = 300.0
var JUMP_VELOCITY = -500.0
@onready var _animated_sprite = $AnimatedSprite2D
var _current_anim := ""
var BallScene = preload("res://ball.tscn")
var can_throw_snowballs := false
var throwdirection = 1;
var auto_throw_snowballs := false
var currently_throwing := false
var is_god := false
@onready var timer = $Timer

@onready var cutscene = $"../Cutscene"
func _ready():
	await get_tree().process_frame
	Global.can_break_rock = false
	if Global.phase == 1:
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await cutscene.show_text_until_input("A and D to move", "Right")
		await cutscene.show_text_until_input("Space to jump", "Jump")
	elif Global.phase == 2:
		var player = get_tree().current_scene.get_node("Player")
		var destination = get_tree().current_scene.get_node("CutsceneTrigger1/CutsceneArea1")
		player.global_position = destination.global_position
		can_throw_snowballs = true
		await get_tree().process_frame
		await cutscene.show_text_until_input("E to throw", "Throw")
	elif Global.phase == 3:
		var player = get_tree().current_scene.get_node("Player")
		var destination = get_tree().current_scene.get_node("CutsceneTrigger2/CutsceneArea2")
		player.global_position = destination.global_position
		can_throw_snowballs = true
		Global.can_break_rock = true
		current_snow_cd_time = 15
		await cutscene.show_text("Your Snowballs can now break rocks.")
	elif Global.phase == 4:
		var player = get_tree().current_scene.get_node("Player")
		var destination = get_tree().current_scene.get_node("CutsceneTrigger3/CutsceneArea3")
		player.global_position = destination.global_position
		can_throw_snowballs = true
		Global.can_break_rock = true
		auto_throw_snowballs = true
		await get_tree().process_frame
		await cutscene.show_text_until_input("press E to toggle autofire", "Throw")
		await cutscene.show_text("You sense the gods presence on the right path.")
	elif Global.phase == 10:
		var player = get_tree().current_scene.get_node("Player")
		var destination = get_tree().current_scene.get_node("CutsceneTrigger4/CutsceneArea4")
		can_throw_snowballs = true
		Global.can_break_rock = true
		auto_throw_snowballs = true
		is_god = true
		player.global_position = destination.global_position
		await cutscene.show_text("You feel freedom to explore the world.")
		await cutscene.show_text("Midair Jump unlocked.")
	elif Global.phase == 20:
		var player = get_tree().current_scene.get_node("Player")
		var destination = get_tree().current_scene.get_node("CutsceneTrigger4/CutsceneArea4")
		player.global_position = destination.global_position
		SPEED = 750.0
		await cutscene.show_text("You sense a dark presence on your left, a new path has been opened.")
	elif Global.phase == 30:
		var player = get_tree().current_scene.get_node("Player")
		var destination = get_tree().current_scene.get_node("CutsceneTrigger4/CutsceneArea4")
		player.global_position = destination.global_position
		JUMP_VELOCITY = -750.0
		await cutscene.show_text("You sense a dark presence where you first entered the mountain.")
	elif Global.phase == 40:
		var player = get_tree().current_scene.get_node("Player")
		var destination = get_tree().current_scene.get_node("CutsceneTrigger4/CutsceneArea4")
		player.global_position = destination.global_position
		can_throw_snowballs = true
		Global.can_break_rock = true
		auto_throw_snowballs = true
		await cutscene.show_text("You sense a dark presence on your right in the cave.")
	else:
		get_tree().change_scene_to_file("res://mainmenu.tscn")
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump"):
		if is_on_floor() or is_god:
			velocity.y = JUMP_VELOCITY
			_play_anim("idlejump")

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("Left", "Right")
	if direction:
		velocity.x = direction * SPEED
		throwdirection = direction
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if(direction == -1):
		_animated_sprite.flip_h = true
	elif(direction == 1):
		_animated_sprite.flip_h = false
	if is_god:
		_animated_sprite.flip_h = !_animated_sprite.flip_h

	
	move_and_slide()
	if(auto_throw_snowballs):
		if(Input.is_action_just_pressed("Throw")):
			currently_throwing = !currently_throwing
		if(currently_throwing):
			if snowball_cd <= 0:
				throw_ball(throwdirection)
				snowball_cd = 10
			
	else:
		if Input.is_action_just_pressed("Throw") and snowball_cd <= 0 and can_throw_snowballs == true:
			throw_ball(throwdirection)
			snowball_cd = current_snow_cd_time
	if is_god:
		if direction != 0:
			if direction == 1:
				_play_anim("god_right")
			else:
				_play_anim("god_left")
		else:
			_play_anim("god_idle")
		
	else:
		if not is_on_floor():
			if direction != 0:
				_play_anim("jump")

		elif direction != 0:
			_play_anim("walk")
		else:
			if _current_anim == "sit" or _current_anim == "stand":
				if _current_anim == "sit" and Input.is_action_just_pressed("Taunt"):
					_play_anim("stand")
				elif Input.is_action_just_pressed("Grab"):
					_play_anim("sit")
			elif Input.is_action_just_pressed("Grab"):
				_play_anim("sit")
			else:
				_play_anim("idle")
	if snowball_cd > 0:
		snowball_cd -= 1
	
		
	if(direction == 0):
		if timer.is_stopped():
			timer.start(randf_range(15.0, 30.0))
	else:
		timer.stop()
	
func _play_anim(anim_name: String) -> void:
		if _current_anim == anim_name:
			return
		_current_anim = anim_name
		_animated_sprite.play(anim_name)
		
func throw_ball(direction):
	var ball = BallScene.instantiate()
	var throw_speed := 500.0    # Horizontal speed
	var throw_height := 400.0   # Upward initial velocity (larger value = higher arc)
	if direction == -1:
		ball.global_position = global_position + Vector2(-20, -20)
	else:
		ball.global_position = global_position + Vector2(20, -20)
	get_parent().add_child(ball)
	if direction == -1:
		ball.velocity = Vector2(-throw_speed, -throw_height)
	else:
		ball.velocity = Vector2(throw_speed, -throw_height)
	
	


func _on_timer_timeout() -> void:
	var i = randi_range(1, 6)
	if i == 1:
		await cutscene.show_text("The mountain is so peaceful.")
	elif i == 2:
		await cutscene.show_text("What a nice view.")
	elif i == 3:
		await cutscene.show_text("I could look at this forever.")
	elif i == 4:
		await cutscene.show_text("Its so quiet.")
	elif i == 5:
		await cutscene.show_text("Not a sound in this mountain.")
	elif i == 6:
		await cutscene.show_text("I just want to sit down and meditate for a while.")
