extends Node

const file_path = "user://savefile.save"
const score_file_path = "user://score.save"
const setting_file_path = "user://setting.save"
const player_file_path = "user://player.save"

const leaderboard_id = "poulpito-poulpito-leader-TaF5"
const leaderboard_id_spelless = "poulpito-poulpito-spelle-Ik0y"
const leaderboard_id_adventure = "poulpito-poulpito-adventure-dummy"

@export var has_died = false

@export var score = 0
@export var best_score = 0
@export var best_score_spelless = 0
@export var best_score_adventure = 0

@export var gamemode = "classic"

@export var player_name = ""

@export var muted = false;
@export var music_bus_value = 100
@export var effect_bus_value = 100
@export var spellbar_opacity_value = 100

@export var master_bus = AudioServer.get_bus_index("Master")
@export var music_bus = AudioServer.get_bus_index("Music")
@export var effects_bus = AudioServer.get_bus_index("Effects")

@export var SHOOT_CD = 5
@export var SHIELD_CD = 15
@export var DASH_CD = 25 
@export var MAGNET_CD = 30

@export var SHOOT_BUFFER = 0.5

@export var SHARK_CD = 10

@export var SNAKE_CD = 15

@export var previous_scene = ""

@export var adventure_health = 3

func _ready():
	load_score()
	load_player()
	load_settings()
	apply_sound_settings()
	update_score_from_all_leaderboards()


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
		best_score = score_file.get_32()
		best_score_spelless = score_file.get_32()
		#best_score_adventure = score_file.get_32()
		
		best_score_spelless = best_score_spelless if typeof(best_score_spelless) != TYPE_NIL else 0
		
		score_file.close()


func save_score():
	print("Saving score...")

	var score_file = FileAccess.open(score_file_path, FileAccess.WRITE)
	score_file.store_32(best_score)
	score_file.store_32(best_score_spelless)
	#score_file.store_32(best_score_adventure)
	score_file.close()


func load_settings():
	print("Loading settings...")

	if not FileAccess.file_exists(setting_file_path):
		print("Aborting, no savefile")
		return

	var setting_file = FileAccess.open(setting_file_path, FileAccess.READ)
	muted = setting_file.get_var()
	music_bus_value = setting_file.get_var()
	effect_bus_value = setting_file.get_var()
	spellbar_opacity_value = setting_file.get_var()
	
	# check for nil values :
	muted = muted if typeof(muted) != TYPE_NIL else false
	music_bus_value = music_bus_value if typeof(music_bus_value) != TYPE_NIL else 100
	effect_bus_value = effect_bus_value if typeof(effect_bus_value) != TYPE_NIL else 100
	spellbar_opacity_value = spellbar_opacity_value if typeof(spellbar_opacity_value) != TYPE_NIL else 100
	
	setting_file.close()


func save_settings():
	print("Saving settings...")
	save_player()
	
	var setting_file = FileAccess.open(setting_file_path, FileAccess.WRITE)
	setting_file.store_var(muted)
	setting_file.store_var(music_bus_value)
	setting_file.store_var(effect_bus_value)
	setting_file.store_var(spellbar_opacity_value)
	setting_file.close()


func load_player():
	print("Loading player data...")

	if not FileAccess.file_exists(player_file_path):
		print("Aborting, no savefile")
		return

	var player_file = FileAccess.open(player_file_path, FileAccess.READ)
	player_name = player_file.get_as_text()
	print("player name from settings : ", player_name)
	player_file.close()


func save_player():
	print("Saving player data...")

	var player_file = FileAccess.open(player_file_path, FileAccess.WRITE)
	player_file.store_string(player_name)
	player_file.close()


func update_score_from_all_leaderboards():
	update_score_from_leaderboard(leaderboard_id, best_score)
	update_score_from_leaderboard(leaderboard_id_spelless, best_score_spelless)


func update_score_from_leaderboard(current_leaderboard_id, current_best_score):
	var all_scores = (await Leaderboards.get_player_scores(current_leaderboard_id)).scores
	print('user logged in ? ', PlayerAccounts.is_logged_in())
	if PlayerAccounts.is_logged_in():
		for curr_score in all_scores:
			if curr_score.is_current_player == true:
				var player_score = curr_score.score
				# disabled as get score does not return value from the right leaderboard
				#if player_score && player_score > current_best_score:
					#print("updating best score from leaderboard : ", player_score)
					#current_best_score = player_score
					#set_current_best_score_from_board_id(leaderboard_id, current_best_score)
					#save_score()
				#elif player_score && player_score < current_best_score:
					#print("updating best score to leaderboard : ", current_best_score)
					#CustomAnalytics.post_new_score(leaderboard_id, current_best_score)


func get_user_platform():
	match OS.get_name():
		"Windows", "macOS", "Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD":
			return "Desktop"
		"Android", "iOS":
			return "Mobile"
		"Web":
			return "Web"


func set_current_mode_best_score(new_score):
	if gamemode == "classic":
		best_score = new_score
	elif gamemode == "spelless":
		best_score_spelless = new_score
	elif gamemode == "adventure":
		best_score_adventure = new_score


func get_current_mode_best_score():
	if gamemode == "classic":
		return best_score
	elif gamemode == "spelless":
		return best_score_spelless
	elif gamemode == "adventure":
		return best_score_adventure


func set_current_best_score_from_board_id(curr_leaderboard_id: String, new_score):
	if curr_leaderboard_id.contains("leader"):
		best_score = new_score
	elif curr_leaderboard_id.contains("spelless"):
		best_score_spelless = new_score
	elif curr_leaderboard_id.contains("adventure"):
		best_score_adventure = new_score


func get_current_mode_leaderboard_id():
	if gamemode == "classic":
		return leaderboard_id
	elif gamemode == "spelless":
		return leaderboard_id_spelless
	elif gamemode == "adventure":
		return leaderboard_id_adventure


func apply_sound_settings():
	apply_sound_setting(music_bus, music_bus_value if not muted else 0)
	apply_sound_setting(effects_bus, effect_bus_value if not muted else 0)


func apply_sound_setting(bus, value):
	if (value > 0):
		var db_value = lerp(-30, 0, value / 100.0)
		AudioServer.set_bus_mute(bus, false)
		AudioServer.set_bus_volume_db(bus, db_value)
	else:
		AudioServer.set_bus_mute(bus, true)
