extends AnimatedSprite2D

@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"
@onready var game_manager: Node = $"../../GameManager"



func _on_shuriken_body_entered(body):
	game_manager.add_shuriken()
	animation_player.play("pickup")
	
