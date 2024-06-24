extends Node2D

const JELLY_SCENE = preload("res://scenes/jellyfish.tscn")

# min pixels between two generated group of jellies
#const group_margin = 20
## min pixels between two jellies of a group
#const jellies_margin = 20
#
## pos X of the jellies generation
const left_x = -85
const right_x = 85
#
## spawn range of jellies 
#const y_min = -150
#const y_max = 150

const CASE_HEIGHT = 33
const GRID_SIZE = 10
const MIN_Y = -165
const MAX_Y = 165
const CASE_CENTER_OFFSET = CASE_HEIGHT / 2

func generate_enemy_positions(num_enemies):
	var positions = []
	var remaining_enemies = num_enemies
	var occupied_cases = []

	while remaining_enemies > 0:
		var group_size = randi_range(1, min(num_enemies - 1, remaining_enemies))
		remaining_enemies -= group_size

		var available_cases = get_available_cases(occupied_cases, group_size)
		if available_cases.size() > 0:
			var start_case = available_cases[randi() % available_cases.size()]
			var new_group = []

			for i in range(group_size):
				var case_y = MIN_Y + (start_case + i) * CASE_HEIGHT + CASE_CENTER_OFFSET
				new_group.append(case_y)
				occupied_cases.append(start_case + i)

			# Marquer la case suivante comme occupée pour assurer l'espacement
			occupied_cases.append(start_case + group_size)

			positions.append(new_group)

	return positions

func get_available_cases(occupied_cases, group_size):
	var available_cases = []

	for i in range(GRID_SIZE - group_size):
		var is_available = true
		for j in range(group_size):
			if i + j in occupied_cases or i + j + 1 in occupied_cases:
				is_available = false
				break
		if is_available:
			available_cases.append(i)

	return available_cases

func clear_and_generate_jellies(direction, num_enemies):
	var jellies = get_children()
	for jelly in jellies:
		remove_child(jelly)
		
	var enemy_positions = generate_enemy_positions(num_enemies)

	for group in enemy_positions:
		for new_pos_y in group:
			var jelly = JELLY_SCENE.instantiate()
			var x_pos = left_x if direction < 0 else right_x
			jelly.position = Vector2(x_pos, new_pos_y)  # Assuming X position is fixed at 0
			add_child(jelly)


func kill_all_entities():
	var jellies = get_children()
	for jelly in jellies:
		jelly.play_death()


# clear all jellies and generate 'number' jelly in a given direction
#func clear_and_generate_jellies(direction, number):
	#var jellies = get_children()
	#for jelly in jellies:
		#remove_child(jelly)
	#for n in number:
		#generate_jelly(direction * -1)
		
	#var jellies_pos = generate_jellies_group_positions(number)
	#for group in jellies_pos:
		#for new_pos_y in group:
			#var jelly = JELLY_SCENE.instantiate()
			#jelly.position.y = new_pos_y
			#if direction < 0:
				#jelly.position.x = left_x
			#if direction > 0:
				#jelly.position.x = right_x
			#add_child(jelly)

#func generate_jellies_group_positions(num_enemies):
	#var positions = []
	#var remaining_enemies = num_enemies
#
	#while remaining_enemies > 0:
		#var group_size = randi() % min(3, remaining_enemies) + 1
		#remaining_enemies -= group_size
#
		#var new_group_start = 0.0
		#if positions.size() > 0:
			#var last_group_end = positions[positions.size() - 1][positions[positions.size() - 1].size() - 1]
			#new_group_start = randi_range(last_group_end + group_margin, y_max - (group_size - 1) * jellies_margin)
		#else:
			#new_group_start = randi_range(y_min, y_max - (group_size - 1) * jellies_margin)
#
		#var new_group = []
		#for i in range(group_size):
			#new_group.append(new_group_start + i * jellies_margin)
#
		#positions.append(new_group)
#
	#return positions

# generate jelly base on direction (wall)
#func generate_jelly(direction):
	#var jelly = JELLY_SCENE.instantiate()
	#
	#var rand_y = randi_range(y_min, y_max)
	## if jellly pos collide with other jelly, regenerate pos
	#while is_colliding_other_jelly(rand_y):
		#rand_y = randi_range(y_min, y_max)
	#jelly.position.y = rand_y
	#
	#if direction > 0:
		#jelly.position.x = left_x
	#if direction < 0:
		#jelly.position.x = right_x
#
	#add_child(jelly)
	#
	#
## check if jelly is collinding with other jelly spawn position
#func is_colliding_other_jelly(rand_y):
	#var jellies = get_children()
	#for curr_jelly in jellies:
		## if distance between jellies is below accepted margin, return colliding
		#if (abs(rand_y - curr_jelly.position.y) < group_margin):
			#return true
	#return false
