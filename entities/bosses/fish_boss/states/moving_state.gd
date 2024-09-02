extends Node

var state_machine: Node = null
@export var move_duration: float = 5.0  # Duration to stay in the Moving state
@export var move_speed: float = 25.0    # Speed of the boss movement towards the player
var player: Node2D = null

func _ready():
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Error: Player node not found in the scene tree!")

func enter_state():
	print("Entering Moving State")
	state_machine.get_parent().get_node("AnimatedSprite2D").play("attack")
	state_machine.get_parent().start_state_timer(move_duration, Callable(self, "on_move_complete"))

func exit_state():
	state_machine.get_parent().get_node("AnimatedSprite2D").stop()

func update_state(delta: float):
	if player && is_instance_valid(player):
		var boss_position = state_machine.get_parent().global_position
		var direction = (player.global_position - boss_position).normalized()
		state_machine.get_parent().global_position += direction * move_speed * delta
		
		# Update facing direction
		update_facing_direction(direction)

func update_facing_direction(direction: Vector2):
	var angle = direction.angle()

	# Determine if the player is to the left or right of the boss
	if direction.x > 0:
		# Player is to the right
		state_machine.get_parent().get_node("AnimatedSprite2D").flip_h = false
	else:
		# Player is to the left
		state_machine.get_parent().get_node("AnimatedSprite2D").flip_h = true
		# Adjust the angle if the sprite is flipped
		angle += PI  # Rotate by 180 degrees

	# Set the boss rotation
	state_machine.get_parent().get_node("AnimatedSprite2D").rotation = angle

func on_move_complete():
	print("Move duration complete. Transitioning to next state.")
	match state_machine.get_previous_state_name():
		"Idle":
			state_machine.change_state("Attacking")
		"Attacking":
			state_machine.change_state("Idle")
		"Spawning":
			state_machine.change_state("Attacking")
