extends Node2D

@export var max_health: int = 100
@export var attack_interval: float = 2.0
@export var idle_interval: float = 5.0
var current_health: int

@onready var state_machine = $StateMachine
@onready var state_timer = $StateTimer

@onready var animated_sprite = $AnimatedSprite2D

@onready var hitbox = $Hitbox
@onready var killzone = $Killzone
@onready var hitmarker = $Hitmarker

var dead = false;
var first_anim = true;

func _ready():
	first_anim = true;
	dead = false;
	
	current_health = max_health
	$ProgressBar.max_value = max_health
	$ProgressBar.value = current_health
	
	# Initialize the StateMachine and add states
	var spawning_state = preload("res://entities/bosses/common/spawning_state.gd").new()
	var idle_state = preload("res://entities/bosses/common/idle_state.gd").new()
	var attacking_state = preload("res://entities/bosses/common/attacking_state.gd").new()
	var dead_state = preload("res://entities/bosses/common/dead_state.gd").new()

	spawning_state.state_machine = state_machine
	idle_state.state_machine = state_machine
	attacking_state.state_machine = state_machine
	dead_state.state_machine = state_machine

	state_machine.add_state("Spawning", spawning_state)
	state_machine.add_state("Idle", idle_state)
	state_machine.add_state("Attacking", attacking_state)
	state_machine.add_state("Dead", dead_state)

	state_machine.set_initial_state("Spawning")

func _physics_process(delta):
	if is_instance_valid(hitbox):
		var nodes = hitbox.get_overlapping_areas()
		for node in nodes:
			# if there is a weapon overlapping and enemie not already dead
			if node.is_in_group("weapons") && not dead:
				take_damage(50)
				# if node is upgraded shield don't get rid of it
				if node != null && (node.name != "Shield" || not node.is_upgraded_shield):
					node.queue_free()
				# start get hit animation
				animated_sprite.stop()
				animated_sprite.play("hit")
				# if node is null, it's coming from a nuke, we don't play the sound to avoid interferance
				if node != null:
					hitmarker.play()
				break

func take_damage(amount: int):
	current_health -= amount
	$ProgressBar.value = current_health
	if current_health <= 0:
		$ProgressBar.value = 0
		dead = true

func _on_animated_sprite_2d_animation_finished():
	# when any animation finish
	if not dead:
		animated_sprite.play("idle")
	elif state_machine.current_state != state_machine.states["Dead"]:
		reset_timer()
		state_machine.change_state("Dead")

func _process(delta: float):
	state_machine._process(delta)

func reset_timer():
	var old_timer = state_timer
	remove_child(old_timer)
	var new_timer = Timer.new()
	add_child(new_timer)
	state_timer = new_timer

# Helper function to start the timer and connect the timeout signal
func start_state_timer(duration: float, target_callable: Callable):
	state_timer.stop()
	state_timer.start(duration)
	state_timer.timeout.connect(target_callable)
