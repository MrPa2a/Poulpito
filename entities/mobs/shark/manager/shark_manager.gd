extends Node2D

@onready var path_right = $Path2DToRight
@onready var path_left = $Path2DToLeft

@onready var shark_spawn_timer = $SharkSpawnTimer
@onready var shark_indicator_timer = $SharkIndicatorTimer

@onready var game_manager = %GameManager

const SHARK = preload("res://entities/mobs/shark/shark.tscn")
const PATH_FOLLOW = preload("res://entities/mobs/shark/utils/shark_path_follow.tscn")

@export var play = false;

var current_indicators = []

# Current Path2D and PathFollow2D
var current_paths = []
var current_paths_follow = []

# Spawn area for sharks to right
const right_min_y = 305
const right_max_y = 605

# Spawn area for sharks to left
const left_min_y = 620
const left_max_y = 920

var is_adventure_mode = false

# Called when the node enters the scene tree for the first time.
func _ready():
	is_adventure_mode = GameVariables.gamemode == "adventure"
	shark_spawn_timer.wait_time = GameVariables.SHARK_CD
	# get a random shark generator (left or right)
	for number in range(game_manager.nb_sharks):
		var random_node_id = randi_range(2, 3)
		var current_path = get_child(random_node_id)
		var new_path = current_path.duplicate()
		var current_path_follow = new_path.get_node("SharkPathFollow")
		var new_current_path_follow = current_path_follow.duplicate()
		apply_pos(new_path, new_current_path_follow)
		new_current_path_follow.play = true
		current_paths_follow.append(new_current_path_follow)
		current_paths.append(new_path)
		add_child(new_path)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_timer_timeout():
	shark_spawn_timer.stop()
	if (play):
		for current_path_follow in current_paths_follow:
			# remove current shark pathing
			current_path_follow.queue_free()
		current_paths_follow = []
			
		for current_path in current_paths:
			remove_child(current_path)
			current_path.queue_free()
		current_paths = []
		
		print("number of sharks to generate :", game_manager.nb_sharks)
		shark_indicator_timer.start()
		for number in range(game_manager.nb_sharks):
			# get random shark path generator
			var random_node_id = randi_range(2, 3)
			var current_path = get_child(random_node_id)
			var new_path = current_path.duplicate()
			var current_path_follow = new_path.get_child(0)
			current_path_follow.play = true
			
			apply_pos(new_path, current_path_follow)
			
			var current_shark_indicator = new_path.get_child(1) as GPUParticles2D
			current_shark_indicator.emitting = true
			current_indicators.append(current_shark_indicator)
			
			current_paths_follow.append(current_path_follow)
			current_paths.append(new_path)
			
			if is_adventure_mode:
				new_path.add_to_group("moving")
			add_child(new_path)
	shark_spawn_timer.start()


# apply new position to the slected shark path
func apply_pos(current_path, current_path_follow):
	var new_pos_y
	var flip_v = current_path_follow.get_child(0).get_node("AnimatedSprite2D").flip_v
	if 	"Left" in current_path.name:
		new_pos_y = randi_range(left_min_y, left_max_y)
		current_path_follow.get_child(0).scale.y *= -1
	else : 
		new_pos_y = randi_range(right_min_y, right_max_y)
	current_path.position.y = new_pos_y
	print("shark global position y : ", current_path.global_position.y)


func _on_shark_indicator_timer_timeout():
	for current_indicator in current_indicators:
		current_indicator.emitting = false
	current_indicators = []


func kill_all_entities():
	for current_path in current_paths:
		var shark = current_path.get_child(0).get_node("Shark")
		if is_adventure_mode:
			if current_path.position.y >= right_min_y && current_path.position.y <= left_max_y:
				if is_instance_valid(shark):
					shark.play_death()
		elif is_instance_valid(shark):
			shark.play_death()


func _on_octopus_octopus_started():
	print("shark timer started")
	shark_spawn_timer.start()
