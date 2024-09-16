extends Node

@export var regen_rate: float = 2.0     # Health regeneration rate (points per second)

var state_machine: Node = null
@onready var regen_timer = $RegenTimer

func enter_state():
	print("Entering Idle State")
	# Set idle state behaviors, e.g., patrolling
	state_machine.get_parent().get_node("AnimatedSprite2D").rotation = 0
	state_machine.get_parent().get_node("AnimatedSprite2D").modulate = Color(1, 1, 1, 1)
	state_machine.get_parent().get_node("AnimatedSprite2D").play("idle")
	state_machine.get_parent().get_node("AnimationPlayer").play("regen")
	state_machine.get_parent().start_state_timer(state_machine.get_parent().idle_interval, Callable(self, "on_idle_complete"))
	regen_timer.start()  # Start health regeneration

func exit_state():
	state_machine.get_parent().get_node("AnimatedSprite2D").stop()
	state_machine.get_parent().get_node("AnimationPlayer").play("RESET")
	regen_timer.stop()  # Stop health regeneration when exiting the state

func update_state(delta: float):
	pass

func _on_regen_timer_timeout():
	regen()
	
func regen():
	# Regenerate health by `regen_rate` points
	state_machine.get_parent().current_health += regen_rate
	# Clamp health to max_health
	state_machine.get_parent().current_health = min(state_machine.get_parent().current_health, state_machine.get_parent().max_health)
	# Update health bar
	state_machine.get_parent().get_node("HealthBar").value = state_machine.get_parent().current_health

func on_idle_complete():
	state_machine.get_parent().reset_timer()
	state_machine.change_state("Summon")
