extends Node2D

@onready var pickable_spawn_timer: Timer = $PickableSpawnTimer
@onready var pickable_decay_timer: Timer = $PickableDecayTimer

@onready var pickables = %Pickables
@onready var octopus = %Octopus

var default_spawn_time
var has_started = false
var boss_mode = false

const CLOCK_SCENE = preload("res://entities/pickables/bonus/clock/pickable_clock.tscn")
const NUKE_SCENE = preload("res://entities/pickables/bonus/nuke/pickable_nuke.tscn")
const UPGRADE_SCENE = preload("res://entities/pickables/bonus/upgrade/pickable_upgrade.tscn")

const PICKABLE_SCENES = [
	CLOCK_SCENE,
	NUKE_SCENE,
	UPGRADE_SCENE,
]

# max and min spawn locations
const min_x = -70
const max_x = 70
const min_y = -165
const max_y = 350

const OFFSET_Y = 480

func get_random_pickable_scene():
	return PICKABLE_SCENES.pick_random()


func generate_pickable(offset = OFFSET_Y):
	var random_scene = get_random_pickable_scene()
	var pickable = random_scene.instantiate()
	
	# generate random position in range
	var rand_x = randi_range(min_x, max_x)
	var rand_y = randi_range(min_y, max_y)
	
	# check if jelly is collinding with other jelly spawn position
	pickable.position.x = rand_x
	pickable.position.y = rand_y + offset
	pickable.add_to_group("moving")
	
	# add coin to the manager
	pickables.add_child(pickable)
	

# Called when the node enters the scene tree for the first time.
func _ready():
	generate_pickable(OFFSET_Y/2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if boss_mode:
		var nb_pickables = pickables.get_child_count()
		if nb_pickables > 0 && pickable_decay_timer.time_left <= 3 && pickable_decay_timer.time_left >= 2:
			var pickables = pickables.get_children()
			for pickable in pickables:
				if pickable.position.y > min_y && pickable.position.y < max_y:
					pickable.get_node("BlinkEffect").play("blink")


func activate_boss_mode():
	if not boss_mode:
		boss_mode = true
		default_spawn_time = pickable_spawn_timer.wait_time
		set_timer_randomness(pickable_spawn_timer)
		pickable_spawn_timer.start()


func deactivate_boss_mode():
	boss_mode = false
	pickable_spawn_timer.stop()
	pickable_decay_timer.stop()
	clean_pickables()


func set_timer_randomness(timer):
	var random_spawn_timing = randi_range(default_spawn_time - 4, default_spawn_time + 4)
	timer.wait_time = random_spawn_timing


func _on_pickable_spawn_timer_timeout():
	generate_pickable(0)
	pickable_decay_timer.start()
	set_timer_randomness(pickable_spawn_timer)
	pickable_spawn_timer.start()


func _on_pickable_decay_timer_timeout():
	pickable_decay_timer.stop()
	if pickables.get_child_count() > 0:
		var pickables = pickables.get_children()
		for pickable in pickables:
			if pickable.position.y > min_y && pickable.position.y < max_y:
				pickable.queue_free()


func clean_pickables():
	var pickables = pickables.get_children()
	for pickable in pickables:
		if pickable.position.y > min_y && pickable.position.y < max_y:
			pickable.queue_free()
