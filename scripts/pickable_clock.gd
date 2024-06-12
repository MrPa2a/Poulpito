extends Area2D

var game_manager

func _ready():
	game_manager = get_tree().get_first_node_in_group("game_manager")

func _on_body_entered(body):
	if body.is_in_group("player"):
		print("reset cooldown")
		game_manager.reset_cooldown()
		queue_free()
