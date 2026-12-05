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
@onready var timer = $Timer

@onready var cutscene = $"../Cutscene"
func _ready():
	await get_tree().process_frame
	await cutscene.show_text("It feels good to be back, so much has changed!")
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump"):
		if is_on_floor():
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


	
	move_and_slide()
	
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
		
	
	


func _on_timer_timeout() -> void:
	var i = randi_range(1, 6)
	if i == 1:
		await cutscene.show_text("The mountain is so peaceful, just like I remembered.")
	elif i == 2:
		await cutscene.show_text("What a nice view, I wish I could remember why I've seen this before.")
	elif i == 3:
		await cutscene.show_text("I could look at this forever and ever.")
	elif i == 4:
		await cutscene.show_text("Its so quiet, yet I feel strange. Deja vu perhaps?")
	elif i == 5:
		await cutscene.show_text("Not a sound in this mountain, just like I remembered.")
	elif i == 6:
		await cutscene.show_text("I just want to sit down and meditate for a while.")
