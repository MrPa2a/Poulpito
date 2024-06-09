extends Node2D

@onready var game_manager = %GameManager

const COIN_SCENE = preload("res://scenes/coin.tscn")
const COIN_SCRIPT = preload("res://scripts/coin.gd")

# max and min spawn locations
const min_x = -70
const max_x = 70
const min_y = -150
const max_y = 150

func generate_coin():
	var coin = COIN_SCENE.instantiate()
	coin.set_script(COIN_SCRIPT)
	
	# generate random position in range
	var rand_x = randi_range(min_x, max_x)
	var rand_y = randi_range(min_y, max_y)
	coin.position.x = rand_x
	coin.position.y = rand_y
	
	# add coin to the manager
	add_child(coin)
	
# Called when the node enters the scene tree for the first time.
func _ready():
	# remove default coin added to the world
	var current_coin = get_child(0)
	remove_child(current_coin)
	generate_coin()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# generate coin if no coin in the world
	var nb_coins = get_child_count()
	if nb_coins == 0:
		generate_coin()
