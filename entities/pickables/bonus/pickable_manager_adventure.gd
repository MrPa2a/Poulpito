extends Node2D

@onready var pickable_spawn_timer: Timer = $PickableSpawnTimer

@onready var pickables = %Pickables
@onready var octopus = %Octopus

var default_spawn_time
var has_started = false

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
