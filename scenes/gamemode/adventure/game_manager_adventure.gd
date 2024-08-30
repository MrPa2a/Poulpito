extends Node

var moving_elements;

@onready var score_label = %ScoreLabel

@onready var jelly_manager = $JellyManager
@onready var shark_manager = %SharkManager
@onready var pickable_manager = $PickableManager
@onready var snake_manager = $SnakeManager
@onready var boss_manager = $BossManager

@onready var octopus = %Octopus

@onready var tile_map = %TileMap

enum GameStates {
	Diving,
	Fighting
}

var current_state = null

var score = 0;
var started = false
var died = false
var generation_done = false
var offset_y = 16
var tile_y = 10

# inital number of jellies
var nb_jellies = 2

# map of coins range and jellies number
var jellies_map = {
	[0,100]: 3,
	[101,200]: 4,
	[201,300]: 5,
	[301,400]: 6,
	[401,500]: 7,
	[501,600]: 5,
	[601,700]: 6,
	[701,800]: 7,
	[801,900]: 8,
	[901,9223372036854775807]: 9
}

# inital number of sharks
var nb_sharks = 1

# map of coins range and shark number
var shark_map = {
	[0,100]: 1,
	[101,200]: 2,
	[201,300]: 2,
	[301,400]: 3,
	[401,500]: 3,
	[501,600]: 4,
	[601,700]: 4,
	[701,800]: 5,
	[801,900]: 5,
	[901,9223372036854775807]: 6
}

# inital number of sharks
var nb_snakes = 1

# map of coins range and shark number
var snake_map = {
	[0,100]: 1,
	[101,200]: 2,
	[201,300]: 2,
	[301,400]: 3,
	[401,500]: 3,
	[501,600]: 3,
	[601,700]: 4,
	[701,800]: 4,
	[801,900]: 4,
	[901,9223372036854775807]: 5
}

# Called when the node enters the scene tree for the first time.
func _ready():
	current_state = GameStates.Diving
	moving_elements = get_tree().get_nodes_in_group("moving")
	GameVariables.score = 0
	GameVariables.has_died = false
	Engine.time_scale = 1
	get_tree().paused = false
	jelly_manager.generate_jellies(1, nb_jellies, false)
	jelly_manager.generate_jellies(-1, nb_jellies, false)
	generate_tile_and_mobs()


func generate_tile_and_mobs():
	var pattern_left = tile_map.tile_set.get_pattern(0)
	var pattern_right = tile_map.tile_set.get_pattern(1)
	tile_map.set_pattern(0, Vector2i(-4,tile_y), pattern_left)
	tile_map.set_pattern(0, Vector2i(3,tile_y), pattern_right)
	jelly_manager.generate_jellies(1, nb_jellies)
	jelly_manager.generate_jellies(-1, nb_jellies)
	pickable_manager.generate_pickable()
	tile_y += offset_y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	score_label.text = str(GameVariables.score)
	if started && current_state == GameStates.Diving:
		shark_manager.play = true;
		moving_elements = get_tree().get_nodes_in_group("moving")
		for element in moving_elements:
			element.position.y -= delta * 15
		score += delta
		if not died:
			GameVariables.score = int(score)
			
			# generate only on multiples of 34 and don't spaw generate at 34 mult
			if GameVariables.score != 0 && GameVariables.score % 34 == 0 && not generation_done:
				update_jelly_number()
				update_shark_number()
				update_snake_number()
				generate_tile_and_mobs()
				generation_done = true
			# reset and allow generate if we passed 34
			elif GameVariables.score != 0 && GameVariables.score % 34 == 1 && generation_done:
				generation_done = false
				
			# go in fight mode to generate boss fight on 100's multiple
			if GameVariables.score != 0 && GameVariables.score % 100 == 0:
				current_state = GameStates.Fighting
				
			# update best score if increased
			if GameVariables.score > GameVariables.get_current_mode_best_score():
				GameVariables.set_current_mode_best_score(GameVariables.score)
				
		clean_overflow_mobs()
		clean_overflow_pickables()
	elif started && current_state == GameStates.Fighting:
		shark_manager.play = false;
		if not boss_manager.has_spawned:
			jelly_manager.kill_all_entities()
			shark_manager.kill_all_entities()
			boss_manager.spawn_boss()
			


func clean_overflow_mobs():
	var jellies = jelly_manager.get_children()
	for jelly in jellies:
		if jelly.position.y < -300:
			jelly.queue_free()
	
	var snakes = snake_manager.snakes.get_children()
	for snake in snakes:
		if snake.position.y <= -600:
			snake.queue_free()


func clean_overflow_pickables():
	var pickables = pickable_manager.pickables.get_children()
	for pick in pickables:
		if pick.position.y < -300:
			pick.queue_free()


# update number of jellies generated
func update_jelly_number():
	for key in jellies_map:
		var min_range = key[0]
		var max_range = key[1]
		if score >= min_range && score <= max_range:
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


# update time of snake generation
func update_snake_number():
	for key in snake_map:
		var min_range = key[0]
		var max_range = key[1]
		if GameVariables.score >= min_range && GameVariables.score <= max_range:
			nb_snakes = snake_map[key]
			print("update snake nb : ", nb_snakes)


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


func upgrade_spells():
	octopus.upgrade_spell = true


func reset_cooldown():
	octopus.reset_all_cooldown()


func nuke_bomb():
	jelly_manager.kill_all_entities()
	shark_manager.kill_all_entities()
	snake_manager.kill_all_entities()


func _on_octopus_started():
	started = true
	shark_manager.play = true
	snake_manager.play = true


func _on_octopus_octopus_died():
	started = false
	died = true


func _on_boss_manager_boss_dead():
	score += 1
	current_state = GameStates.Diving
