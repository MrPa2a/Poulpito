extends Node
class_name StateMachine

var states = {}
var current_state = null
var current_state_name = null
var previous_state_name = null

func add_state(name: String, state: Node):
	states[name] = state

func set_initial_state(name: String):
	if states.has(name):
		current_state = states[name]
		current_state_name = name
		current_state.enter_state()

func change_state(name: String):
	if states.has(name) and current_state != states[name]:
		current_state.exit_state()
		previous_state_name = current_state_name
		current_state = states[name]
		current_state_name = name
		current_state.enter_state()

func _process(delta: float):
	if current_state:
		current_state.update_state(delta)

func get_previous_state_name():
	return previous_state_name

func get_current_state_name():
	return current_state_name
