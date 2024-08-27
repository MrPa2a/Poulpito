extends Node

var state_machine: Node = null

func enter_state():
	print("Entering Idle State")
	# Set idle state behaviors, e.g., patrolling
	state_machine.get_parent().get_node("AnimatedSprite2D").modulate = Color(1, 1, 1, 1)
	state_machine.get_parent().get_node("AnimatedSprite2D").play("idle")
	state_machine.get_parent().start_state_timer(state_machine.get_parent().idle_interval, Callable(self, "on_idle_complete"))

func exit_state():
	pass

func update_state(delta: float):
	# Additional logic during idle (e.g., patrolling) can go here
	pass

func on_idle_complete():
	print("Idle duration complete. Switching to Attacking State.")
	state_machine.get_parent().reset_timer()
	state_machine.change_state("Attacking")
