extends Area2D

@export_file("*.tscn") var next_level: String

var finished := false
@onready var victory: AudioStreamPlayer2D = $Victory

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if finished or not body.is_in_group("player"):
		return
	if get_tree().get_nodes_in_group("enemy").size() > 0:
		show_message("DEFEAT ALL ENEMIES")
		return

	finished = true
	show_message("LEVEL COMPLETE")
	Music.stop()
	victory.play()
	await get_tree().create_timer(2.0).timeout

	var target = next_level if next_level != "" else "res://Assets/title/title.tscn"
	Music.play()
	get_tree().change_scene_to_file(target)

func show_message(text: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	var label := Label.new()
	label.text = text
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color(0.91, 0.19, 0.24))
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	layer.add_child(label)
	add_child(layer)
	get_tree().create_timer(2.0).timeout.connect(layer.queue_free)
