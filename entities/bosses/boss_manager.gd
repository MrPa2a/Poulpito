extends Node

var FISH_BOSS = preload("res://entities/bosses/fish_boss/fish_boss.tscn")
var MAGE_BOSS = preload("res://entities/bosses/mage/mage_boss.tscn")

var BOSSES = [
	FISH_BOSS,
	MAGE_BOSS
]

var current_boss_index: int = 0

signal boss_dead

@export var has_spawned = false

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if has_spawned:
		if get_child_count() == 0:
			boss_dead.emit()
			has_spawned = false


func spawn_boss():
	var BOSS = BOSSES[current_boss_index]
	var boss = BOSS.instantiate()
	add_child(boss)
	has_spawned = true
	current_boss_index = (current_boss_index + 1) % BOSSES.size()
