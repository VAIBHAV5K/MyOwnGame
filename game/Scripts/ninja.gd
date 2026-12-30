extends CharacterBody2D


const SPEED = 130.0
const JUMP_VELOCITY = -400.0
const SLIDE_SPEED = 220.0
const SLIDE_TIME = 0.45
const DASH_SPEED = 600
const MAX_HEALTH = 100
const BLADE_DAMAGE = 40                  # katana and tessen
const KUNAI_ANIM = "throw_kunai"         # must match your animation names
const SHURIKEN_ANIM = "throw_shuriken"
const RELEASE_FRAME = 2                  # frame where the weapon leaves the hand

@export var kunai_scene: PackedScene     # drag kunai.tscn here in the Inspector
@export var shuriken_scene: PackedScene  # drag shuriken.tscn here
@export var kunai_count := 3
@export var shuriken_count := 3

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var idle_shape: CollisionShape2D = $CollisionShape2D
@onready var slide_shape: CollisionPolygon2D = $SlideShape
@onready var attack_area: Area2D = $AttackArea
@onready var katana_shape: CollisionShape2D = $AttackArea/KatanaShape


var action = ""
var facing := 1
var time_left = 0.0
var health := MAX_HEALTH
var has_thrown := false

func _ready() -> void:
	katana_shape.disabled = true
	attack_area.body_entered.connect(_on_attack_hit)
	add_to_group("player")
	update_ammo_hud.call_deferred()

func _on_attack_hit(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(BLADE_DAMAGE)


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
			
		elif Input.is_action_just_pressed("katana") and is_on_floor():
			#action = "katana"
			#idle_shape.disabled = true
			#katana_shape.disabled = false
			#animated_sprite.play("katana")
			start_attack("katana")
			
		elif Input.is_action_just_pressed("tessen") and is_on_floor():
			#action = "tessen"
			#idle_shape.disabled = true
			#katana_shape.disabled = false
			#animated_sprite.play("tessen")
			start_attack("katana")
		
		elif Input.is_action_just_pressed("kunai") and is_on_floor() and kunai_count > 0:
			start_throw(KUNAI_ANIM)

		elif Input.is_action_just_pressed("shuriken") and is_on_floor() and shuriken_count > 0:
			start_throw(SHURIKEN_ANIM)
			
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
			
	elif action == "throw":
		velocity.x = 0
		if not has_thrown and animated_sprite.frame >= RELEASE_FRAME:
			throw_weapon()
		if not animated_sprite.is_playing():
			action = ""
			
	elif action == "hurt":
		velocity.x = 0
		if not animated_sprite.is_playing():
			action = ""

	elif action == "dead":
		velocity.x = 0
		if not animated_sprite.is_playing():
			get_tree().reload_current_scene()
	
	move_and_slide()
	
func start_attack(attack_name: String) -> void:
	action = attack_name
	attack_area.scale = Vector2(facing, 1) 
	katana_shape.disabled = false             
	animated_sprite.play(attack_name)

func start_throw(anim_name: String) -> void:
	action = "throw"
	has_thrown = false
	animated_sprite.play(anim_name)

func throw_weapon() -> void:
	has_thrown = true
	var weapon
	if animated_sprite.animation == KUNAI_ANIM:
		weapon = kunai_scene.instantiate()
		kunai_count -= 1
	else:
		weapon = shuriken_scene.instantiate()
		shuriken_count -= 1

	weapon.direction = facing
	get_tree().current_scene.add_child(weapon)
	weapon.global_position = global_position + Vector2(30 * facing, -50)
	update_ammo_hud()

func add_ammo(type: String, amount: int) -> void:
	if type == "kunai":
		kunai_count += amount
	else:
		shuriken_count += amount
	update_ammo_hud()

func update_ammo_hud() -> void:
	var hud = get_tree().current_scene.get_node_or_null("HUD")
	if hud:
		hud.set_kunai(kunai_count)
		hud.set_shuriken(shuriken_count)

func take_damage(amount: int) -> void:
	if action == "dead":
		return

	health = max(health - amount, 0)

	var hud = get_tree().current_scene.get_node_or_null("HUD")
	if hud:
		hud.set_health(health)

	# stop whatever we were doing
	idle_shape.set_deferred("disabled", false)
	slide_shape.set_deferred("disabled", true)
	katana_shape.set_deferred("disabled", true)

	if health == 0:
		action = "dead"
		animated_sprite.play("death")
	else:
		action = "hurt"
		animated_sprite.play("hurt")
