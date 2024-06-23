extends Area2D

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var animation_player = $AnimationPlayer

var game_manager

func _ready():
	game_manager = get_tree().get_first_node_in_group("game_manager")
	animated_sprite_2d.material.set_shader_parameter("flash_opacity", 0)

func _on_body_entered(body):
	if body.is_in_group("player"):
		print("upgrade_pickup")
		animation_player.play("upgrade_pickup_animation")
		game_manager.upgrade_spells()
