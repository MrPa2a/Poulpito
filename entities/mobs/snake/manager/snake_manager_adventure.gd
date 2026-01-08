extends Node2D

@onready var snake_spawn_timer = $SnakeSpawnTimer

@onready var game_manager = %GameManager

@onready var snakes = %Snakes

const SNAKE = preload("res://entities/mobs/snake/snake.tscn")

@export var play = false;

# Spawn area for snake to right
const min_x = -70
const max_x = 70


# Called when the node enters the scene tree for the first time.
func _ready():
	snake_spawn_timer.wait_time = GameVariables.SNAKE_CD
	# get a random shark generator (left or right)
	for number in range(game_manager.nb_snakes):
		generate_snake()


func _process(delta):
	if (play):
		for snake in snakes.get_children():
			if not snake.dead:
				snake.global_position.y -= delta * game_manager.moving_speed * 2.5
			else:
				snake.global_position.y += delta * game_manager.moving_speed * 1.2


func generate_snake():
	var snake = SNAKE.instantiate()
	var x_pos = randi_range(min_x, max_x)
	var y_pos = randi_range(20, 60)
	snakes.add_child(snake)
	snake.position.y = y_pos
	snake.position.x = x_pos


func _on_timer_timeout():
	snake_spawn_timer.stop()
	if (play):
		print("number of snakes to generate :", game_manager.nb_snakes)
		for number in range(game_manager.nb_sharks):
			generate_snake()
	snake_spawn_timer.start()


func kill_all_entities():
	var snakes = snakes.get_children()
	for snake in snakes:
		if snake.position.y >= -520:
			snake.play_death()


func _on_octopus_octopus_started():
	print("snake timer started")
	snake_spawn_timer.start()
