extends Node

var state_machine: Node = null
var player: Node2D = null
var is_charging = false

@export var projectile_scene = preload("res://entities/bosses/mage/spell/projectile.tscn")

func _ready():
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Error: Player node not found in the scene tree!")

func enter_state():
	print("Entering Attacking State")
	# Implement attack behavior, e.g., shooting projectiles
	state_machine.get_parent().get_node("AnimatedSprite2D").rotation = 0
	state_machine.get_parent().start_state_timer(state_machine.get_parent().attack_interval, Callable(self, "on_attack_complete"))
	
	# Play the charging animation
	state_machine.get_parent().get_node("AnimatedSprite2D").play("charge_attack")
	is_charging = true


func exit_state():
	# Stop the charging animation if the state changes prematurely
	state_machine.get_parent().get_node("AnimatedSprite2D").stop()
	#state_machine.get_parent().get_node("AnimatedSprite2D").play("idle")
	#state_machine.get_parent().get_node("AnimatedSprite2D").disconnect("animation_finished", Callable(self, "fire_projectile"))


func update_state(delta: float):
	# Continous behavior during attack (if any)
	pass


func fire_projectile():
	is_charging = false
	state_machine.get_parent().get_node("AnimatedSprite2D").play("idle")
	var direction = 0;
	for i in 8:
		print("---Firing a projectile")
		
		# Instance the projectile
		var projectile = projectile_scene.instantiate()
		
		# Set the projectile's initial position
		projectile.position = Vector2(0,0)
		
		var radians = deg_to_rad(direction)
		# Calculate the direction towards the predicted position
		projectile.direction = Vector2(cos(radians), sin(radians))
		direction += 45
		
		# Add the projectile to the scene tree
		state_machine.get_parent().add_child(projectile)
		
		# Fire the next projectile after a short delay
		#await get_tree().create_timer(0.2).timeout


func on_attack_complete():
	print("Attack completed. Switching to Idle State.")
	state_machine.get_parent().reset_timer()
	state_machine.change_state("Idle")


func _on_animated_sprite_2d_animation_finished():
	# prevent fire to be called from other context when animation finish 
	if state_machine.get_current_state_name() == "Attacking":
		fire_projectile()
