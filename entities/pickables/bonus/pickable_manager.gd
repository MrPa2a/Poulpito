extends Node2D

@onready var game_manager = %GameManager
@onready var coin_manager = %CoinManager

@onready var pickable_spawn_timer: Timer = $PickableSpawnTimer
@onready var pickable_decay_timer: Timer = $PickableDecayTimer

@onready var pickables = %Pickables
@onready var octopus = %Octopus

var default_spawn_time
var has_started = false

const CLOCK_SCENE = preload("res://entities/pickables/bonus/clock/pickable_clock.tscn")
const DOUBLE_SCENE = preload("res://entities/pickables/bonus/double/pickable_double.tscn")
const BOMB_SCENE = preload("res://entities/pickables/bonus/bomb/pickable_bomb.tscn")
const NUKE_SCENE = preload("res://entities/pickables/bonus/nuke/pickable_nuke.tscn")
const UPGRADE_SCENE = preload("res://entities/pickables/bonus/upgrade/pickable_upgrade.tscn")

const PICKABLE_SCENES = [
	CLOCK_SCENE,
	DOUBLE_SCENE,
	BOMB_SCENE,
	NUKE_SCENE,
	UPGRADE_SCENE,
]

const PICKABLE_SPELLESS_SCENES = [
	DOUBLE_SCENE,
	BOMB_SCENE,
	NUKE_SCENE,
]

# max and min spawn locations
const min_x = -70
const max_x = 70
const min_y = -150
const max_y = 150

func get_random_pickable_scene():
	var gamemode = GameVariables.gamemode
	var pickable_list = PICKABLE_SCENES if gamemode == "classic" else PICKABLE_SPELLESS_SCENES
	return pickable_list.pick_random()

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
	pickable_decay_timer.start()
	
# Called when the node enters the scene tree for the first time.
func _ready():
	# remove default coin added to the world
	var current_pickable = pickables.get_child(0)
	pickables.remove_child(current_pickable)
	current_pickable.queue_free()
	default_spawn_time = pickable_spawn_timer.wait_time
	set_timer_randomness(pickable_spawn_timer)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# generate pickable if no coin in the world
	var nb_pickables = pickables.get_child_count()
	if nb_pickables == 0 && pickable_spawn_timer.time_left == 0 && has_started:
		set_timer_randomness(pickable_spawn_timer)
		pickable_spawn_timer.start()
	if nb_pickables > 0 && pickable_decay_timer.time_left <= 3 && pickable_decay_timer.time_left >= 2:
		pickables.get_child(0).get_node("BlinkEffect").play("blink")


func set_timer_randomness(timer):
	var random_spawn_timing = randi_range(default_spawn_time - 10, default_spawn_time + 10)
	timer.wait_time = random_spawn_timing


func is_colliding_other_coin(rand_x, rand_y):
	var coins = coin_manager.get_children()
	for coin in coins:
		# if distance between coins is below accepted margin, return colliding
		if (abs(rand_y - coin.position.y) < 20) || (abs(rand_x - coin.position.x) < 20) :
			return true
	return false


func _on_pickable_spawn_timer_timeout():
	pickable_spawn_timer.stop()
	if pickables.get_child_count() == 0:
		generate_pickable()


func _on_pickable_decay_timer_timeout():
	pickable_decay_timer.stop()
	if pickables.get_child_count() > 0:
		pickables.get_child(0).queue_free()


func _on_octopus_octopus_started():
	print("pickable timer started")
	pickable_spawn_timer.start()
	has_started = true
