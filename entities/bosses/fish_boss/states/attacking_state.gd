extends Node

var state_machine: Node = null
var player: Node2D = null
var is_charging = false

@export var projectile_scene = preload("res://entities/bosses/fish_boss/spell/projectile.tscn")

func _ready():
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Error: Player node not found in the scene tree!")

func enter_state():
	print("Entering Attacking State")
	# Implement attack behavior, e.g., shooting projectiles
	state_machine.get_parent().get_node("AnimatedSprite2D").rotation = 0
	state_machine.get_parent().start_state_timer(state_machine.get_parent().attack_interval, Callable(self, "on_attack_complete"))
		
	# Wait for the animation to finish before launching the projectile
	#state_machine.get_parent().get_node("AnimatedSprite2D").connect("animation_finished", Callable(self, "fire_projectile"))
	
	# Play the charging animation
	state_machine.get_parent().get_node("AnimatedSprite2D").play("charge_attack")
	is_charging = true


func exit_state():
	# Stop the charging animation if the state changes prematurely
	state_machine.get_parent().get_node("AnimatedSprite2D").play("idle")
	#state_machine.get_parent().get_node("AnimatedSprite2D").disconnect("animation_finished", Callable(self, "fire_projectile"))

func update_state(delta: float):
	# Continous behavior during attack (if any)
	pass

func fire_projectile():
	is_charging = false
	state_machine.get_parent().get_node("AnimatedSprite2D").play("idle")
	if is_instance_valid(player):
		for i in 3:
			print("---Firing a projectile")
			
			# Instance the projectile
			var projectile = projectile_scene.instantiate()
			
			# Set the projectile's initial position
			projectile.position = Vector2(0,0)
			
			var boss_position = state_machine.get_parent().global_position
			
			# Predict the player's future position
			var predicted_position = predict_player_position(player.global_position, player.velocity, boss_position, projectile.speed)
			
			# Calculate the direction towards the predicted position
			var direction = (predicted_position - boss_position).normalized()
			projectile.direction = direction
			
			# Add the projectile to the scene tree
			state_machine.get_parent().add_child(projectile)
			
			# Fire the next projectile after a short delay
			await get_tree().create_timer(0.2).timeout

func predict_player_position(player_position: Vector2, player_velocity: Vector2, projectile_position: Vector2, projectile_speed: float) -> Vector2:
	# Calculate the distance between the boss and the player
	var distance = player_position.distance_to(projectile_position)
	
	# Estimate the time it will take for the projectile to reach the player's current position
	var time_to_reach = distance / projectile_speed
	
	# Adjust the player's predicted position to be closer to the current position
	# Reduce the time_to_reach slightly to anticipate player movement better
	var reduced_time_to_reach = time_to_reach * 0.2  # Adjust this factor as needed
	
	# Predict the player's future position based on their velocity and the adjusted time
	var future_position = player_position + player_velocity * reduced_time_to_reach
	
	return future_position

func on_attack_complete():
	print("Attack completed. Switching to Idle State.")
	state_machine.get_parent().reset_timer()
	state_machine.change_state("Moving")


func _on_animated_sprite_2d_animation_finished():
	# prevent fire to be called from other context when animation finish 
	if state_machine.get_current_state_name() == "Attacking":
		fire_projectile()
