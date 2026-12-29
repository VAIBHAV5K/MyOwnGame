# Open this in the script editor, then File > Run.
# It creates grunt.tres in the same folder.
@tool
extends EditorScript

const SIZE := Vector2(192, 128)
const ANIMS := {
	"idle": [6, 8, true],
	"walk": [8, 10, true],
	"attack": [6, 10, false],
	"hurt": [3, 10, false],
	"death": [6, 8, false]
}

func _run() -> void:
	var folder: String = get_script().resource_path.get_base_dir()
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim in ANIMS:
		var info: Array = ANIMS[anim]
		var sheet: Texture2D = load(folder + "/grunt_" + anim + ".png")
		frames.add_animation(anim)
		frames.set_animation_speed(anim, info[1])
		frames.set_animation_loop(anim, info[2])
		for i in info[0]:
			var piece := AtlasTexture.new()
			piece.atlas = sheet
			piece.region = Rect2(Vector2(i * SIZE.x, 0), SIZE)
			frames.add_frame(anim, piece)
	ResourceSaver.save(frames, folder + "/grunt.tres")
	print("Done: " + folder + "/grunt.tres")
