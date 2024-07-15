extends Node2D

@onready var game_manager = %GameManager

const COIN_SCENE = preload("res://scenes/coin.tscn")

@export var double_coin = false

# max and min spawn locations
const min_x = -70
const max_x = 70
const min_y = -150
const max_y = 150

var current_coins = []


func generate_coin(is_doubled = false, first_time = false, from_bomb = false):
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
	
	if from_bomb:
		coin.neutral = true
		current_coins.append(coin)
	
	# add coin to the manager
	add_child(coin)


# Called when the node enters the scene tree for the first time.
func _ready():
	# remove default coin added to the world
	var current_coin = get_child(0)
	current_coin.queue_free()
	generate_coin(false, true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# generate coin if no coin in the world
	var nb_coins = get_child_count()
	if nb_coins == 0:
		generate_coin(double_coin)
	var double_coin_timer = game_manager.double_coin_timer as Timer
	if double_coin_timer && double_coin_timer.time_left <= 3:
		var animation_player = get_child(0).get_node("BlinkEffect") as AnimationPlayer
		var remaining_time = 3 - double_coin_timer.time_left
		print('remaining time : ', remaining_time)
		animation_player.stop()
		animation_player.play("blink")
		animation_player.seek(remaining_time)
 

func change_coins():
	for coin in get_children():
		coin.doubled = !coin.doubled


func coin_bomb():
	# generate 10 coins
	for i in range(10):
		generate_coin(false, false, true)
	
	# wait 2 sec and play blink for 3 sec 
	await get_tree().create_timer(2).timeout
	for coin in current_coins:
		if is_instance_valid(coin):
			var animation_player = coin.get_node("BlinkEffect") as AnimationPlayer
			animation_player.play("blink")
	await get_tree().create_timer(3).timeout
	
	var pickup_coins_from_bomb = 0
	var remaining_coins_from_bomb = 0
	# remove coins
	for coin in current_coins:
		if is_instance_valid(coin) && !coin.get_node("AnimationPlayer").is_playing():
			coin.queue_free()
			remaining_coins_from_bomb += 1
	pickup_coins_from_bomb = 10 - remaining_coins_from_bomb
	CustomAnalytics.bomb_earn_coin_count += pickup_coins_from_bomb
	current_coins = []
