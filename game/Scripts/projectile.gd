#extends Area2D
#
#@export var speed := 400.0
#@export var damage := 30
#@export var life_time := 2.0      # disappears after this many seconds
#
#var direction := 1                # the ninja sets this: 1 = right, -1 = left
#
#func _ready() -> void:
#	body_entered.connect(_on_body_entered)
#	for child in get_children():
#		if child is Sprite2D or child is AnimatedSprite2D:
#			child.flip_h = direction < 0
#
#func _physics_process(delta: float) -> void:
#	position.x += speed * direction * delta
#	life_time -= delta
#	if life_time <= 0:
#		queue_free()
#
#func _on_body_entered(body: Node2D) -> void:
#	if is_queued_for_deletion():
#		return
#	if body.has_method("take_damage"):
#		body.take_damage(damage)
#	queue_free()                  # stops at enemies, walls and crates
#
#
#

extends Area2D

@export var speed := 400.0
@export var damage := 30
@export var life_time := 2.0      # disappears after this many seconds

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var throw_sfx: AudioStreamPlayer2D = $ThrowSFX

var direction := 1                # the ninja sets this: 1 = right, -1 = left

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	sprite.flip_h = direction < 0
	sprite.play("throw")          # the flying/spinning animation
	throw_sfx.play()

func _physics_process(delta: float) -> void:
	position.x += speed * direction * delta
	life_time -= delta
	if life_time <= 0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion() or body.is_in_group("player"):
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()                  # stops at enemies, walls and crates
