extends Area2D

@onready var animation_player = $AnimationPlayer
@onready var animated_sprite_2d = $AnimatedSprite2D

@export var doubled = false;
@export var neutral = false;

var game_manager

func _ready():
	game_manager = get_tree().get_first_node_in_group("game_manager")
	animated_sprite_2d.material.set_shader_parameter("flash_opacity", 0)

	
func _physics_process(delta):
	if animated_sprite_2d.animation != "double_coin" && doubled:
		animated_sprite_2d.animation = "double_coin"
	elif animated_sprite_2d.animation != "neutral_coin" && neutral:
		animated_sprite_2d.animation = "neutral_coin"
		animated_sprite_2d.self_modulate = Color(1, 1, 1, 0.7)
	elif animated_sprite_2d.animation != "default" && !doubled && !neutral:
		animated_sprite_2d.animation = "default"
		
	# Get nodes overlapping the coin
	var nodes = get_overlapping_areas()
	for node in nodes:
		if node.name == "Magnet" && !neutral:
			# move coin towards the players
			position += (node.get_parent().position - position) / node.magnet_speed

func _on_body_entered(body):
	var nb_point = 2 if doubled else 1
	if body.is_in_group("player"):
		print("+", nb_point, " coin !")
		game_manager.add_point(nb_point)
		CustomAnalytics.natural_earn_coin_count += 1
		if doubled:
			CustomAnalytics.double_earn_coin_count += 1
		animation_player.play("pickup_animation")
