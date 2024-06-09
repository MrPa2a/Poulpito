extends PathFollow2D

@export var play = false

# Called when the node enters the scene tree for the first time.
func _ready():
	progress_ratio = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if play && progress_ratio < 0.99:
		progress_ratio += delta * .15
