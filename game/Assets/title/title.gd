extends Control

@export_file("*.tscn") var game_scene: String    # pick your game scene in the Inspector

@onready var name_edit: LineEdit = $NameEdit
@onready var play_button: Button = $PlayButton
@onready var menu_theme: AudioStreamPlayer2D = $MenuTheme

func _ready() -> void:
	Music.stop()
	menu_theme.play()
	play_button.pressed.connect(start_game)
	name_edit.text_submitted.connect(func(_text): start_game())   # Enter key
	name_edit.grab_focus()                                        # type straight away

func start_game() -> void:
	if game_scene == "":
		push_error("Set Game Scene on the Title node in the Inspector")
		return

	var typed := name_edit.text.strip_edges()
	PlayerData.player_name = typed if typed != "" else "Shinobi"
	Music.play()
	get_tree().change_scene_to_file(game_scene)
