extends CharacterBody2D


const SPEED = 130.0
const JUMP_VELOCITY = -400.0
const SLIDE_SPEED = 220.0
const SLIDE_TIME = 0.45
const DASH_SPEED = 600


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var idle_shape: CollisionShape2D = $CollisionShape2D
@onready var slide_shape: CollisionPolygon2D = $SlideShape
@onready var katana_shape: CollisionShape2D = $KatanaShape



var action = ""
var facing := 1
var time_left = 0.0



func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var direction := Input.get_axis("move_left", "move_right")
	
	if Input.is_action_just_pressed("jump") and is_on_floor() and (action == "" or action == "slide"):
		velocity.y = JUMP_VELOCITY
		animated_sprite.play("jump")

	if action == "":
		if direction > 0:
			facing = 1
			animated_sprite.flip_h = false
		elif direction < 0:
			facing = -1
			animated_sprite.flip_h = true


		velocity.x = direction * SPEED
	
	
		if not is_on_floor():
			animated_sprite.play("jump")
		elif direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
	
		if Input.is_action_just_pressed("slide") and is_on_floor():
			action = "slide"
			time_left = SLIDE_TIME
			idle_shape.disabled = true
			slide_shape.disabled = false
			animated_sprite.play("slide")
			
		if Input.is_action_just_pressed("katana") and is_on_floor():
			action = "katana"
			idle_shape.disabled = true
			katana_shape.disabled = false
			animated_sprite.play("katana")
			
		elif Input.is_action_just_pressed("tessen") and is_on_floor():
			action = "tessen"
			idle_shape.disabled = true
			katana_shape.disabled = false
			animated_sprite.play("tessen")
			
	elif action == "slide":
		velocity.x = facing * SLIDE_SPEED
		time_left -= delta
		if time_left <= 0:
			action = ""
			idle_shape.disabled = false
			slide_shape.disabled = true
	
	elif action == "katana" or action == "tessen":
		if animated_sprite.frame > 1 and animated_sprite.frame <= 5:
			velocity.x = facing * DASH_SPEED
		else:
			velocity.x = 0
		
		if not animated_sprite.is_playing():
			action = ""
			idle_shape.disabled = false
			katana_shape.disabled = true

	move_and_slide()
