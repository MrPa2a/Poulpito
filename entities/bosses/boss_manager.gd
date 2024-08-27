extends Node

var FISH_BOSS = preload("res://entities/bosses/fish_boss/fish_boss.tscn")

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
	var fish_boss = FISH_BOSS.instantiate()
	add_child(fish_boss)
	has_spawned = true
