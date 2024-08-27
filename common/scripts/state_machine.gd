extends Node
class_name StateMachine

var states = {}
var current_state = null

func add_state(name: String, state: Node):
	states[name] = state

func set_initial_state(name: String):
	if states.has(name):
		current_state = states[name]
		current_state.enter_state()

func change_state(name: String):
	if states.has(name) and current_state != states[name]:
		current_state.exit_state()
		current_state = states[name]
		current_state.enter_state()

func _process(delta: float):
	if current_state:
		current_state.update_state(delta)
