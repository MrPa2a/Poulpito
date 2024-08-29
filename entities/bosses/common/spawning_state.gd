extends Node

var state_machine: Node = null

func enter_state():
	# Play spawn animation or other spawning logic
	print("Entering Spawning State")
	state_machine.get_parent().get_node("AnimatedSprite2D").play("spawning")
	state_machine.get_parent().get_node("Killzone").get_node("CollisionShape2D").disabled = true
	state_machine.get_parent().get_node("Hitbox").get_node("CollisionShape2D").disabled = true
	state_machine.get_parent().get_node("AnimatedSprite2D").modulate = Color(1, 1, 1, 0.5)  # Example of spawning effect
	state_machine.get_parent().start_state_timer(1.0, Callable(self, "on_spawning_complete"))

func exit_state():
	# Clean up or reset any spawning-specific things
	state_machine.get_parent().get_node("AnimatedSprite2D").modulate = Color(1, 1, 1, 1)  # Reset transparency
	state_machine.get_parent().get_node("Killzone").get_node("CollisionShape2D").disabled = false
	state_machine.get_parent().get_node("Hitbox").get_node("CollisionShape2D").disabled = false

func update_state(delta: float):
	pass

func on_spawning_complete():
	state_machine.get_parent().reset_timer()
	state_machine.change_state("Moving")
