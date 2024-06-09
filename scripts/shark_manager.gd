extends Node2D

@onready var path_right = $Path2DToRight
@onready var path_left = $Path2DToLeft
@onready var timer = $Timer

@onready var game_manager = %GameManager

const SHARK = preload("res://scenes/shark.tscn")
const PATH_FOLLOW = preload("res://scenes/shark_path_follow.tscn")

@export var play = false;

# Current Path2D and PathFollow2D
var current_paths = []
var current_paths_follow = []

# Spawn area for sharks to right
const right_min_y = 305
const right_max_y = 605

# Spawn area for sharks to left
const left_min_y = 620
const left_max_y = 920

# Called when the node enters the scene tree for the first time.
func _ready():
	timer.wait_time = GameVariables.SHARK_CD
	# get a random shark generator (left or right)
	for number in range(game_manager.nb_sharks):
		var random_node_id = randi_range(1, 2)
		var current_path = get_child(random_node_id)
		var new_path = current_path.duplicate()
		var current_path_follow = new_path.get_node("SharkPathFollow")
		var new_current_path_follow = current_path_follow.duplicate()
		apply_pos(new_path, new_current_path_follow)
		new_current_path_follow.play = true
		current_paths_follow.append(new_current_path_follow)
		current_paths.append(new_path)
		add_child(new_path)
	print_tree_pretty()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_timer_timeout():
	timer.stop()
	if (play):
		print("before change")
		print_tree_pretty()
		for current_path_follow in current_paths_follow:
			# remove current shark pathing
			current_path_follow.queue_free()
			current_paths_follow.erase(current_path_follow)
			
		for current_path in current_paths:
			remove_child(current_path)
			current_path.queue_free()
			current_paths.erase(current_path)
			
		#for number in range(game_manager.nb_sharks):
			
		
		print("number of sharks to generate :", game_manager.nb_sharks)
		for number in range(game_manager.nb_sharks):
			# get random shark path generator
			var random_node_id = randi_range(1, 2)
			var current_path = get_child(random_node_id)
			var new_path = current_path.duplicate()
			#if random_node_id == 0:
				#new_path.name = str(new_path.name) + "Left"
			#else:
				#new_path.name = str(new_path.name) + "Right"
			var current_path_follow = new_path.get_child(0)
			apply_pos(new_path, current_path_follow)
			current_path_follow.play = true
			current_paths_follow.append(current_path_follow)
			current_paths.append(new_path)
			new_path.add_child(current_path_follow)
			add_child(new_path)
	print("after change")
	print_tree_pretty()
	timer.start()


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
