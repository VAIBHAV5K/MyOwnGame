extends Node

@onready var kill_label: Label = $"../HUD/Card/KillLabel"
@onready var kunai_label: Label = $"../HUD/Card/KunaiLabel"
@onready var shuriken_label: Label = $"../HUD/Card/ShurikenLabel"


var kills = 0
var kunai = 0
var shuriken = 0

func add_kills():
	kills += 1
	kill_label.text = str(kills)

func add_kunai():
	kunai += 1
	kunai_label.text = str(kunai)

func add_shuriken():
	shuriken += 1
	shuriken_label.text = str(shuriken)
