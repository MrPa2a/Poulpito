extends PathFollow2D

@export var play = false

var timer_ended = false

# Called when the node enters the scene tree for the first time.
func _ready():
	progress_ratio = 0
	await get_tree().create_timer(1.5).timeout
	timer_ended = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if play && timer_ended && progress_ratio < 0.99:
		progress_ratio += delta * .15
