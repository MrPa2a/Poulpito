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
var base_speed = 15.0
var moving_speed = 15.0

# inital number of jellies
var nb_jellies = 2

# map of coins range and jellies number
var jellies_map = {
	[0,50]: 3,
	[51,100]: 3,
	[101,150]: 3,
	[151,200]: 4,
	[201,250]: 4,
	[251,300]: 4,
	[301,350]: 5,
	[351,400]: 5,
	[401,450]: 5,
	[451,500]: 6,
	[501,550]: 6,
	[551,600]: 6,
	[601,650]: 7,
	[651,700]: 7,
	[701,750]: 7,
	[751,800]: 8,
	[801,850]: 8,
	[851,900]: 8,
	[901,950]: 9,
	[951,INF]: 9
}

# inital number of sharks
var nb_sharks = 1

# map of coins range and shark number
var shark_map = {
	[0,50]: 1,
	[51,100]: 1,
	[101,150]: 2,
	[151,200]: 2,
	[201,250]: 2,
	[251,300]: 2,
	[301,350]: 3,
	[351,400]: 3,
	[401,450]: 3,
	[451,500]: 3,
	[501,550]: 4,
	[551,600]: 4,
	[601,650]: 4,
	[651,700]: 4,
	[701,750]: 5,
	[751,800]: 5,
	[801,850]: 5,
	[851,900]: 5,
	[901,950]: 6,
	[951,INF]: 6
}

# inital number of sharks
var nb_snakes = 1

# map of coins range and shark number
var snake_map = {
	[0,50]: 1,
	[51,100]: 1,
	[101,150]: 2,
	[151,200]: 2,
	[201,250]: 2,
	[251,300]: 2,
	[301,350]: 3,
	[351,400]: 3,
	[401,450]: 3,
	[451,500]: 3,
	[501,550]: 3,
	[551,600]: 3,
	[601,650]: 4,
	[651,700]: 4,
	[701,750]: 4,
	[751,800]: 4,
	[801,850]: 4,
	[851,900]: 4,
	[901,950]: 5,
	[951,INF]: 5
}

# Called when the node enters the scene tree for the first time.
func _ready():
	current_state = GameStates.Diving
	moving_elements = get_tree().get_nodes_in_group("moving")
	GameVariables.score = 0
	GameVariables.has_died = false
	GameVariables.adventure_health = 3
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


func get_lowest_tile_y():
	var lowest_y = -INF
	# Iterate through all the tiles in the TileMap
	for cell in tile_map.get_used_cells(0):
		# Get the local position of the cell within the TileMap
		var cell_position = tile_map.map_to_local(cell)
		# Convert the local position to global world coordinates
		var world_position = tile_map.to_global(cell_position)
		# Check if this Y position is the lowest
		if world_position.y > lowest_y:
			lowest_y = world_position.y
	return lowest_y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	score_label.text = str(GameVariables.score)
	if started && current_state == GameStates.Diving:
		shark_manager.play = true;
		snake_manager.play = true;
		moving_elements = get_tree().get_nodes_in_group("moving")
		for element in moving_elements:
			element.position.y -= delta * moving_speed
		score += delta * (moving_speed / base_speed)
		if not died:
			GameVariables.score = int(score)
			
			if get_lowest_tile_y() < 120:
				update_jelly_number()
				update_shark_number()
				update_snake_number()
				generate_tile_and_mobs()
				
			# go in fight mode to generate boss fight on 50's multiple
			if GameVariables.score != 0 && GameVariables.score % 50 == 0:
				current_state = GameStates.Fighting
				
			# update best score if increased
			if GameVariables.score > GameVariables.get_current_mode_best_score():
				GameVariables.set_current_mode_best_score(GameVariables.score)
				
		clean_overflow_mobs()
		clean_overflow_pickables()
	elif started && current_state == GameStates.Fighting:
		shark_manager.play = false
		snake_manager.play = false
		pickable_manager.activate_boss_mode()
		if not boss_manager.has_spawned:
			jelly_manager.kill_all_entities()
			shark_manager.kill_all_entities()
			snake_manager.kill_all_entities()
			pickable_manager.clean_pickables()
			boss_manager.spawn_boss()
			# update moving speed here so it's only triggered once
			update_moving_speed()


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


func update_moving_speed():
	# update mooving speed base of jellies number for dummy scaling update
	moving_speed = int(moving_speed * 1.2)
	print("new moving speed : ", moving_speed)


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
	pickable_manager.deactivate_boss_mode()
