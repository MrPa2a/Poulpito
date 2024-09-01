extends Area2D

@onready var timer = $Timer
@onready var shield_sound = $ShieldSound

var is_upgraded_shield = false
var can_deal_damage = true;

# Called when the node enters the scene tree for the first time.
func _ready():
	timer.start(3)
	shield_sound.play()
	
func _process(delta):
	if timer.time_left <= 1.6 && timer.time_left >= 0:
			get_node("BlinkEffect").play("blink")

func _on_timer_timeout():
	queue_free()
