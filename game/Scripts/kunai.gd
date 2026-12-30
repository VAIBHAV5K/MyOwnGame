extends AnimatedSprite2D

@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"
@onready var game_manager: Node = $"../../GameManager"



func _on_kunai_body_entered(body):
	game_manager.add_kunai()
	animation_player.play("pickup")
