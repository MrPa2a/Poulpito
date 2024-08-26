extends Node

var moving_elements;

@onready var score_label = %ScoreLabel

@onready var jelly_manager = $JellyManager
@onready var pickable_manager = $PickableManager

@onready var octopus = %Octopus

@onready var spawn_timer = $SpawnTimer

@onready var tile_map = %TileMap

var score = 0;
var started = false
var died = false
var offset_y = 16
var tile_y = 10

# inital number of jellies
var nb_jellies = 2

# map of coins range and jellies number
var jellies_map = {
	[0,20]: 3,
	[21,40]: 4,
	[41,60]: 5,
	[61,80]: 6,
	[81,100]: 7,
	#[17,25]: 5,
	#[26,32]: 6,
	#[33,40]: 7,
	#[41,70]: 8,
	#[71,1000000000]: 9
}


# Called when the node enters the scene tree for the first time.
func _ready():
	moving_elements = get_tree().get_nodes_in_group("moving")
	GameVariables.score = 0
	GameVariables.has_died = false
	Engine.time_scale = 1
	get_tree().paused = false
	spawn_timer.wait_time = 34.5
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
	tile_y += offset_y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if started:
		moving_elements = get_tree().get_nodes_in_group("moving")
		for element in moving_elements:
			element.position.y -= delta * 15
		score += delta
		if not died:
			GameVariables.score = int(score)
			if GameVariables.score > GameVariables.get_current_mode_best_score():
				GameVariables.set_current_mode_best_score(GameVariables.score)
		score_label.text = str(GameVariables.score)
	clean_overflow_mobs()
	clean_overflow_pickables()


func clean_overflow_mobs():
	var jellies = jelly_manager.get_children()
	for jelly in jellies:
		if jelly.position.y < -300:
			jelly.queue_free()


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
	#shark_manager.kill_all_entities()


func _on_octopus_started():
	started = true
	spawn_timer.start()


func _on_octopus_octopus_died():
	started = false
	died = true


func _on_spawn_timer_timeout():
	update_jelly_number()
	generate_tile_and_mobs()

