extends Area2D

@export_enum("kunai", "shuriken") var type := "kunai"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var picked := false

func _ready() -> void:
	sprite.play("idle")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if picked or not body.is_in_group("player"):
		return
	picked = true

	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if type == "kunai":
		game_manager.add_kunai()
	else:
		game_manager.add_shuriken()

	animation_player.play("pickup")     # your animation hides it and calls queue_free
