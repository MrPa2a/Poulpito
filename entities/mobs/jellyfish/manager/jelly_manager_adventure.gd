extends Node2D

const JELLY_SCENE = preload("res://entities/mobs/jellyfish/jellyfish.tscn")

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

const CASE_HEIGHT = 32
const GRID_SIZE = 15
const MIN_Y = -165
const MAX_Y = 315
const CASE_CENTER_OFFSET = CASE_HEIGHT / 2

const OFFSET_Y = 480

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


func generate_jellies(direction, num_enemies, with_offset = true):
	var enemy_positions = generate_enemy_positions(num_enemies)
	for group in enemy_positions:
		for new_pos_y in group:
			var jelly = JELLY_SCENE.instantiate()
			jelly.add_to_group("moving")
			var x_pos = left_x if direction < 0 else right_x
			jelly.position = Vector2(x_pos, new_pos_y + (OFFSET_Y if with_offset else 0)) # Assuming X position is fixed at 0
			add_child(jelly)


func kill_all_entities():
	var jellies = get_children()
	for jelly in jellies:
		if jelly.position.y >= -240 && jelly.position.y <= 240:
			jelly.play_death()
