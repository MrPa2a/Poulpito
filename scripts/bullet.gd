extends Area2D

var speed = 300

@onready var bullet_sound = $BulletSound

func _ready():
	bullet_sound.play()

func _physics_process(delta):
	# Handle bullet movement
	position += transform.x * speed * delta
