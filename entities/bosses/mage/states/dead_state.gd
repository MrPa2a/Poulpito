extends Node

var state_machine: Node = null

func enter_state():
	# Play spawn animation or other spawning logic
	print("Entering Dead State")
	state_machine.get_parent().get_node("AnimatedSprite2D").rotation = 0
	state_machine.get_parent().get_node("AnimatedSprite2D").stop()
	state_machine.get_parent().get_node("AnimatedSprite2D").play("dead")
	state_machine.get_parent().get_node("Killzone").get_node("CollisionShape2D").disabled = true
	state_machine.get_parent().get_node("Hitbox").get_node("CollisionShape2D").disabled = true
	state_machine.get_parent().start_state_timer(0.8, Callable(self, "on_death_complete"))

func exit_state():
	pass

func update_state(delta: float):
	pass

func on_death_complete():
	state_machine.get_parent().queue_free()
