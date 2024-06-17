extends Node

const file_path = "user://savefile.save"
const score_file_path = "user://score.save"
const setting_file_path = "user://setting.save"

@export var has_died = false

@export var score = 0
@export var best_score = 0

@export var muted = false;

@export var SHOOT_CD = 5
@export var SHIELD_CD = 15
@export var DASH_CD = 25 
@export var MAGNET_CD = 30

@export var SHARK_CD = 10

func _ready():
	load_score()
	load_settings()

func load_score():
	print("Loading score...")

	if not FileAccess.file_exists(score_file_path) && not FileAccess.file_exists(file_path):
		print("Aborting, no savefile")
		return
	if not FileAccess.file_exists(score_file_path) && FileAccess.file_exists(file_path):
		var old_score_file = FileAccess.open(file_path, FileAccess.READ)
		best_score = int(old_score_file.get_line())
		old_score_file.close()
	else :
		var score_file = FileAccess.open(score_file_path, FileAccess.READ)
		best_score = score_file.get_var(best_score)
		score_file.close()

func save_score():
	print("Saving score...")

	var score_file = FileAccess.open(score_file_path, FileAccess.WRITE)
	score_file.store_var(best_score)
	score_file.close()

func load_settings():
	print("Loading settings...")

	if not FileAccess.file_exists(setting_file_path):
		print("Aborting, no savefile")
		return

	var setting_file = FileAccess.open(setting_file_path, FileAccess.READ)
	muted = setting_file.get_var(muted)
	print("is muted from settings : ", muted)
	setting_file.close()

func save_settings():
	print("Saving settings...")

	var setting_file = FileAccess.open(setting_file_path, FileAccess.WRITE)
	setting_file.store_var(muted)
	setting_file.close()
