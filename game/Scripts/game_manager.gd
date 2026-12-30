extends Node

var kills := 0
var kunai := 3
var shuriken := 3

func _ready() -> void:
	add_to_group("game_manager")      # lets other scripts find this node
	update_hud.call_deferred()        # wait until the HUD is ready

func add_kills() -> void:
	kills += 1
	update_hud()

func add_kunai() -> void:
	kunai += 1
	update_hud()

func add_shuriken() -> void:
	shuriken += 1
	update_hud()

func has_weapon(type: String) -> bool:
	if type == "kunai":
		return kunai > 0
	return shuriken > 0

func use_weapon(type: String) -> void:
	if type == "kunai":
		kunai -= 1
	else:
		shuriken -= 1
	update_hud()

func update_hud() -> void:
	var hud = get_tree().current_scene.get_node_or_null("HUD")
	if hud:
		hud.set_kills(kills)
		hud.set_kunai(kunai)
		hud.set_shuriken(shuriken)
