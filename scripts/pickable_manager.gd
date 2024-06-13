extends Node2D

@onready var game_manager = %GameManager
@onready var coin_manager = %CoinManager

@onready var pickable_timer = $PickableTimer
@onready var pickables = $Pickables

const CLOCK_SCENE = preload("res://scenes/pickable_clock.tscn")
const DOUBLE_SCENE = preload("res://scenes/pickable_double.tscn")

const PICKABLE_SCENES = [
	CLOCK_SCENE,
	#DOUBLE_SCENE
]

# max and min spawn locations
const min_x = -70
const max_x = 70
const min_y = -150
const max_y = 150

func get_random_pickable_scene():
	return PICKABLE_SCENES.pick_random()

func generate_pickable():
	var random_scene = get_random_pickable_scene()
	var pickable = random_scene.instantiate()
	
	# generate random position in range
	var rand_x = randi_range(min_x, max_x)
	var rand_y = randi_range(min_y, max_y)
	while is_colliding_other_coin(rand_x, rand_y):
		rand_x = randi_range(min_x, max_x)
		rand_y = randi_range(min_y, max_y)
	# check if jelly is collinding with other jelly spawn position
	pickable.position.x = rand_x
	pickable.position.y = rand_y
	
	# add coin to the manager
	pickables.add_child(pickable)
	
# Called when the node enters the scene tree for the first time.
func _ready():
	# remove default coin added to the world
	var current_pickable = pickables.get_child(0)
	pickables.remove_child(current_pickable)
	pickable_timer.start()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# generate coin if no coin in the world
	var nb_pickables = pickables.get_child_count()
	if nb_pickables == 0 && pickable_timer.time_left == 0:
		pickable_timer.start()


func _on_timer_timeout():
	pickable_timer.stop()
	if pickables.get_child_count() == 0:
		generate_pickable()


func is_colliding_other_coin(rand_x, rand_y):
	var coins = coin_manager.get_children()
	for coin in coins:
		# if distance between coins is below accepted margin, return colliding
		if (abs(rand_y - coin.position.y) < 20) || (abs(rand_x - coin.position.x) < 20) :
			return true
	return false
