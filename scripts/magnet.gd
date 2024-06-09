extends Area2D

@onready var timer = $Timer
@onready var magnet_sound = $MagnetSound

# Called when the node enters the scene tree for the first time.
func _ready():
	timer.start(10)
	magnet_sound.play()

func _on_timer_timeout():
	queue_free()
