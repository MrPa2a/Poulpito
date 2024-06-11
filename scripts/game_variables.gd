extends Node

const file_path = "user://savefile.save"

@export var has_died = false

@export var score = 0
@export var best_score = 0

@export var SHOOT_CD = 5
@export var SHIELD_CD = 15
@export var DASH_CD = 25 
@export var MAGNET_CD = 30

@export var SHARK_CD = 10

func _ready():
	load_score()

func load_score():
	print("Loading...")

	var save_file = FileAccess
	if not FileAccess.file_exists(file_path):
		print("Aborting, no savefile")
		return

	var save_game = FileAccess.open(file_path, FileAccess.READ)
	best_score = int(save_game.get_line())
	save_game.close()

func save_score():
	print("Saving...")

	var save_game = FileAccess.open(file_path, FileAccess.WRITE)
	save_game.store_line(str(best_score))
	save_game.close()
