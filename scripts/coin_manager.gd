extends Node2D

@onready var game_manager = %GameManager

const COIN_SCENE = preload("res://scenes/coin.tscn")
const COIN_SCRIPT = preload("res://scripts/coin.gd")

@export var double_coin = false

# max and min spawn locations
const min_x = -70
const max_x = 70
const min_y = -150
const max_y = 150

func generate_coin(is_doubled = false, first_time=false):
	var coin = COIN_SCENE.instantiate()
	coin.doubled = is_doubled
	
	# generate random position in range
	var rand_x = randi_range(min_x, max_x)
	var rand_y = randi_range(min_y, max_y)
	coin.position.x = rand_x
	coin.position.y = rand_y
	
	if first_time:
		if abs(coin.position.x) - 20 < 0 && abs(coin.position.y) - 20 < 0:
			coin.position.x = coin.position.x + 20 if coin.position.x > 0 else coin.position.x - 20
			coin.position.y = coin.position.y + 20 if coin.position.y > 0 else coin.position.y - 20
	
	# add coin to the manager
	add_child(coin)
	
# Called when the node enters the scene tree for the first time.
func _ready():
	# remove default coin added to the world
	var current_coin = get_child(0)
	current_coin.queue_free()
	generate_coin(double_coin, true)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# generate coin if no coin in the world
	var nb_coins = get_child_count()
	if nb_coins == 0:
		generate_coin(double_coin)
	else :
		if game_manager.double_coin_timer && game_manager.double_coin_timer.time_left <= 3 && game_manager.double_coin_timer.time_left >= 2:
			get_child(0).get_node("BlinkEffect").play("blink")
 
func change_coins():
	for coin in get_children():
		coin.doubled = !coin.doubled
