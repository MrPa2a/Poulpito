extends Area2D

@onready var timer = $Timer
@onready var shield_sound = $ShieldSound

# Called when the node enters the scene tree for the first time.
func _ready():
	timer.start(3)
	shield_sound.play()

func _on_timer_timeout():
	queue_free()
