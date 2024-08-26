extends Node

@onready var jelly_manager = %JellyManager
@onready var shark_manager = %SharkManager
@onready var coin_manager = %CoinManager

@onready var octopus = %Octopus

@onready var label = $"../ScoreLabel"
@onready var hint_label = %HintLabel

@export var double_coin_timer : Timer

# inital number of jellies
var nb_jellies = 1

# map of coins range and jellies number
var jellies_map = {
	[0,2]: 1,
	[3,5]: 2,
	[6,10]: 3,
	[11,16]: 4,
	[17,25]: 5,
	[26,32]: 6,
	[33,50]: 7,
	[51,70]: 8,
	[71,9223372036854775807]: 9
}

# inital number of sharks
var nb_sharks = 0

# map of coins range and shark number
var shark_map = {
	[0,5]: 0,
	[6,15]: 1,
	[16,25]: 2,
	[26,40]: 3,
	[41,59]: 4,
	[60,81]: 5,
	[82,9223372036854775807]: 6,
}

func _ready():
	hint_label.visible = GameVariables.best_score == 0 && GameVariables.best_score_spelless == 0
	GameVariables.score = 0
	GameVariables.has_died = false
	Engine.time_scale = 1
	get_tree().paused = false
	jelly_manager.clear_and_generate_jellies(1, nb_jellies)
	shark_manager.play = true;


# add a point when coin is grabbed, update best score
func add_point(score):
	GameVariables.score += score
	if GameVariables.score > GameVariables.get_current_mode_best_score():
		GameVariables.set_current_mode_best_score(GameVariables.score)
	label.text = str(GameVariables.score) 
	print("score: ", GameVariables.score)
	
	update_jelly_number()
	update_shark_number()


# update number of jellies generated
func update_jelly_number():
	for key in jellies_map:
		var min_range = key[0]
		var max_range = key[1]
		if GameVariables.score >= min_range && GameVariables.score <= max_range:
			var tmp_number = jellies_map[key] 
			var final_number = tmp_number
			if tmp_number == 2:
				var numbers = [tmp_number-1, tmp_number]
				var weights = [3, 6]
				final_number = weighted_random(numbers, weights)
			elif tmp_number >= 3:
				var numbers = [tmp_number-2, tmp_number-1, tmp_number]
				var weights = [1, 3, 6]
				final_number = weighted_random(numbers, weights)
			nb_jellies = final_number
			print("update jelly nb : ", nb_jellies)


# update time of sharks generation
func update_shark_number():
	for key in shark_map:
		var min_range = key[0]
		var max_range = key[1]
		if GameVariables.score >= min_range && GameVariables.score <= max_range:
			nb_sharks = shark_map[key]
			print("update shark nb : ", nb_sharks)


func reset_cooldown():
	octopus.reset_all_cooldown()


func double_coin():
	#if we pickup a double bonus while bonus already applied
	if double_coin_timer != null && double_coin_timer.time_left > 0:
		#restart the timer and quit context
		double_coin_timer.stop()
		double_coin_timer.start()
		return
	
	coin_manager.double_coin = true
	coin_manager.change_coins()
	
	double_coin_timer = Timer.new()
	add_child(double_coin_timer)
	double_coin_timer.wait_time = 12
	double_coin_timer.one_shot = true
	double_coin_timer.start()
	double_coin_timer.timeout.connect(_on_coin_timer_timeout)


func _on_coin_timer_timeout():
	coin_manager.double_coin = false
	coin_manager.change_coins()
	double_coin_timer = null


func weighted_random(items, weights):
	# Accumulate the weights
	for i in range(1, weights.size()):
		weights[i] += weights[i - 1]
	# Generate a random number between 0 and the sum of weights
	var random = randi_range(0, weights[weights.size() - 1])
	# Find the index of the first weight that is greater than the random number
	for j in range(weights.size()):
		if weights[j] >= random:
			return items[j]


func coin_bomb():
	print("coin_bomb")
	coin_manager.coin_bomb()


func upgrade_spells():
	octopus.upgrade_spell = true


func nuke_bomb():
	jelly_manager.kill_all_entities()
	shark_manager.kill_all_entities()


func _on_octopus_octopus_collided(direction):
	print("collided from octopus")
	update_jelly_number()
	jelly_manager.clear_and_generate_jellies(direction, nb_jellies)


func _on_octopus_octopus_started():
	hint_label.visible = false
