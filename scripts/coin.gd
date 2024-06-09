extends Area2D

@onready var animation_player = $AnimationPlayer

var game_manager

var magnet_speed = 30

func _ready():
	game_manager = get_tree().get_first_node_in_group("game_manager")

func _physics_process(delta):
	# Get nodes overlapping the coin
	var nodes = get_overlapping_areas()
	for node in nodes:
		if node.name == "Magnet":
			# move coin towards the players
			position += (node.get_parent().position - position) / magnet_speed

func _on_body_entered(body):
	if body.is_in_group("player"):
		print("+1 coin !")
		game_manager.add_point()
		animation_player.play("pickup_animation")
