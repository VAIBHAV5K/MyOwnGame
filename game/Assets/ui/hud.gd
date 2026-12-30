extends CanvasLayer

@onready var name_label: Label = $Card/NameLabel
@onready var health_bar: TextureProgressBar = $Card/HealthBar
@onready var kill_label: Label = $Card/KillLabel
@onready var kunai_label: Label = $Card/KunaiLabel
@onready var shuriken_label: Label = $Card/ShurikenLabel

func _ready() -> void:
	set_player_name(PlayerData.player_name)

func set_player_name(player_name: String) -> void:
	name_label.text = player_name.to_upper()

func set_health(value: int) -> void:
	health_bar.value = value     

func set_kills(amount: int) -> void:
	kill_label.text = str(amount)

func set_kunai(amount: int) -> void:
	kunai_label.text = str(amount)

func set_shuriken(amount: int) -> void:
	shuriken_label.text = str(amount)
