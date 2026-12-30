extends CharacterBody2D

const SPEED = 40.0

@export var patrol_distance := 120.0
@export var wait_time := 1.0
@export var max_health := 100
@export var detect_range := 180.0    # starts coming for you inside this
@export var attack_range := 45.0     # close enough to swing
@export var attack_cooldown := 1.0   # pause between swings
@export var damage := 20

@onready var death: AudioStreamPlayer2D = $Death
@onready var hit: AudioStreamPlayer2D = $Hit

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var floor_check: RayCast2D = $FloorCheck
@onready var wall_check: RayCast2D = $WallCheck

var health := 0
var health_bar: ProgressBar
var start_x := 0.0
var direction := 1     
var wait_left := 0.0
var is_hurt := false
var is_dead := false
var is_attacking := false
var cooldown_left := 0.0
var player: Node2D


func _ready() -> void:
	start_x = position.x
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	health = max_health
	make_health_bar()
	add_to_group("enemy")
	
#func _physics_process(delta: float) -> void:
#	if not is_on_floor():
#		velocity += get_gravity() * delta
#	
#	cooldown_left -= delta
#	
#	if is_hurt or is_dead:
#		velocity.x = 0
#		move_and_slide()
#		return
#
#
#	if wait_left > 0:
#		# Standing still, then turn around
#		velocity.x = 0
#		sprite.play("idle")
#		wait_left -= delta
#		if wait_left <= 0:
#			turn_around()
#	else:
#		# Walking
#		velocity.x = direction * SPEED
#		sprite.play("walk")
#
#		var reached_end = direction == 1 and position.x >= start_x + patrol_distance
#		var reached_start = direction == -1 and position.x <= start_x
#		var at_edge = is_on_floor() and not floor_check.is_colliding()
#		var blocked = wall_check.is_colliding() and not wall_check.get_collider() is CharacterBody2D
#
#		if reached_end or reached_start or at_edge or blocked:
#			wait_left = wait_time
#			velocity.x = 0
#
#	move_and_slide()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	cooldown_left -= delta

	if is_hurt or is_dead or is_attacking:
		velocity.x = 0
		move_and_slide()
		return

	if sees_player():
		chase_player()
	else:
		patrol(delta)

	move_and_slide()

func sees_player() -> bool:
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return false
	var gap = player.global_position - global_position
	return abs(gap.x) <= detect_range and abs(gap.y) <= 60

func chase_player() -> void:
	wait_left = 0.0    # forget any patrol pause
	var gap_x = player.global_position.x - global_position.x

	# Face the player
	if gap_x > 4:
		set_direction(1)
	elif gap_x < -4:
		set_direction(-1)

	var at_edge = is_on_floor() and not floor_check.is_colliding()
	var blocked = wall_check.is_colliding() and not wall_check.get_collider() is CharacterBody2D

	if abs(gap_x) <= attack_range:
		velocity.x = 0
		if cooldown_left <= 0:
			is_attacking = true
			sprite.play("attack")
		else:
			sprite.play("idle")
	elif at_edge or blocked:
		velocity.x = 0          # don't walk off the platform
		sprite.play("idle")
	else:
		velocity.x = direction * SPEED
		sprite.play("walk")

func patrol(delta: float) -> void:
	if wait_left > 0:
		velocity.x = 0
		sprite.play("idle")
		wait_left -= delta
		if wait_left <= 0:
			set_direction(-direction)
	else:
		velocity.x = direction * SPEED
		sprite.play("walk")

		var reached_end = direction == 1 and position.x >= start_x + patrol_distance
		var reached_start = direction == -1 and position.x <= start_x
		var at_edge = is_on_floor() and not floor_check.is_colliding()
		var blocked = wall_check.is_colliding() and not wall_check.get_collider() is CharacterBody2D

		if reached_end or reached_start or at_edge or blocked:
			wait_left = wait_time
			velocity.x = 0

func set_direction(new_direction: int) -> void:
	direction = new_direction
	sprite.flip_h = direction < 0
	floor_check.position.x = 30 * direction
	wall_check.target_position.x = 23 * direction
	floor_check.force_raycast_update()
	wall_check.force_raycast_update()

#func take_damage() -> void:
#	if is_dead:
#		return
#	health -= 1
#	is_attacking = false
#	if health <= 0:
#		is_dead = true
#		sprite.play("death")
#		game_manager.add_kills()
#	else:
#		is_hurt = true
#		sprite.play("hurt")

func make_health_bar() -> void:
	health_bar = ProgressBar.new()
	health_bar.show_percentage = false
	health_bar.max_value = max_health
	health_bar.value = health
	health_bar.size = Vector2(32, 4)
	health_bar.position = Vector2(-16, -96)    # above his head

	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.1, 0.05, 0.05)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.75, 0.08, 0.12)
	health_bar.add_theme_stylebox_override("background", back)
	health_bar.add_theme_stylebox_override("fill", fill)
	add_child(health_bar)

func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	health_bar.value = health
	is_attacking = false
	if health <= 0:
		is_dead = true
		get_tree().get_first_node_in_group("game_manager").add_kills()
		health_bar.hide()
		set_deferred("collision_layer", 0)
		set_physics_process(false)      # weapons fly past a dead body
		sprite.play("death")
		death.play()
	else:
		is_hurt = true
		sprite.play("hurt")
		hit.play()

func _on_animation_finished() -> void:
	if is_dead:
		queue_free()      # remove him from the game
	elif is_hurt:
		is_hurt = false   # go back to patrolling
	elif is_attacking:
		is_attacking = false
		cooldown_left = attack_cooldown

func _on_frame_changed() -> void:
	# frame 3 is the moment the blade swings forward
	if not is_attacking or sprite.animation != "attack" or sprite.frame != 3:
		return
	if player == null:
		return

	var gap = player.global_position - global_position
	var in_front = gap.x * direction > -10
	if in_front and abs(gap.x) <= attack_range + 15 and abs(gap.y) <= 60:
		player.take_damage(damage)
		
