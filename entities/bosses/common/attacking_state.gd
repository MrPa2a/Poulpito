extends Node

var state_machine: Node = null

func enter_state():
	print("Entering Attacking State")
	# Implement attack behavior, e.g., shooting projectiles
	fire_projectile()
	state_machine.get_parent().get_node("AnimatedSprite2D").rotation = 0
	state_machine.get_parent().get_node("AnimatedSprite2D").play("attack")
	state_machine.get_parent().start_state_timer(state_machine.get_parent().attack_interval, Callable(self, "on_attack_complete"))

func exit_state():
	pass

func update_state(delta: float):
	# Continous behavior during attack (if any)
	pass

func fire_projectile():
	print("---Firing a projectile")
	# Add the projectile firing logic here

func on_attack_complete():
	print("Attack completed. Switching to Idle State.")
	state_machine.get_parent().reset_timer()
	state_machine.change_state("Moving")
