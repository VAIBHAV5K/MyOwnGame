# Open this in the script editor, then File > Run.
# It creates shinobi.tres in the same folder.
@tool
extends EditorScript

const SIZE := Vector2(192, 128)
const ANIMS := {
	"idle": [6, 8, true],
	"run": [8, 12, true],
	"jump": [3, 10, false],
	"slide": [4, 10, true],
	"katana": [8, 16, false],
	"tessen": [8, 16, false],
	"throw": [5, 12, false],
	"attackcombo": [6, 14, false],
	"hurt": [3, 10, false],
	"death": [6, 8, false]
}

func _run() -> void:
	var folder: String = get_script().resource_path.get_base_dir()
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim in ANIMS:
		var info: Array = ANIMS[anim]
		var sheet: Texture2D = load(folder + "/shinobi_" + anim + ".png")
		frames.add_animation(anim)
		frames.set_animation_speed(anim, info[1])
		frames.set_animation_loop(anim, info[2])
		for i in info[0]:
			var piece := AtlasTexture.new()
			piece.atlas = sheet
			piece.region = Rect2(Vector2(i * SIZE.x, 0), SIZE)
			frames.add_frame(anim, piece)
	ResourceSaver.save(frames, folder + "/shinobi.tres")
	print("Done: " + folder + "/shinobi.tres")
