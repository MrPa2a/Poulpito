extends Area2D

@onready var timer = $Timer
@onready var magnet_sound = $MagnetSound

var magnet_speed = 30

# Called when the node enters the scene tree for the first time.
func _ready():
	timer.start(7)
	magnet_sound.play()

func _on_timer_timeout():
	queue_free()
