extends Node

var state_machine: Node = null
var player: Node2D = null

@export var summon_interval: float = 1.5

var FISH_BOMB = preload("res://entities/bosses/fish_bomb/fish_bomb.tscn")

func _ready():
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Error: Player node not found in the scene tree!")

func enter_state():
	print("Entering Summon State")
	# play summon animation
	state_machine.get_parent().get_node("AnimatedSprite2D").play("summon")
	state_machine.get_parent().start_state_timer(summon_interval, Callable(self, "_on_summon_complete"))
	
	await get_tree().create_timer(0.8).timeout

	if state_machine.get_parent().get_node("Fishes").get_child_count() == 0:
		# spawn fish bomb
		var x_start = -40  # Starting X position
		var y_start = -120  # Starting Y position
		var x_offset = 80  # The difference between left (-40) and right (40)
		var y_offset = 240  # The difference between top (-120) and bottom (120)
		for i in 4:
			var fish = FISH_BOMB.instantiate()
			state_machine.get_parent().get_node("Fishes").add_child(fish)
			var x = x_start + (i % 2) * x_offset  # Alternates between -40 and 40
			var y = y_start + (i / 2) * y_offset  # Alternates between -120 and 120
			fish.position = Vector2(x, y)


func exit_state():
	state_machine.get_parent().get_node("AnimatedSprite2D").stop()

func update_state(delta: float):
	pass

func _on_summon_complete():
	state_machine.get_parent().reset_timer()
	state_machine.change_state("Attacking")

