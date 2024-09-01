extends Area2D

var speed = 300

var can_deal_damage = true;

@onready var bullet_sound = $BulletSound

func _ready():
	bullet_sound.play()

func _physics_process(delta):
	# Handle bullet movement
	position += transform.x * speed * delta
	
	# remove bullet if it hits tilemap
	for overlap_area in get_overlapping_bodies():
		if overlap_area.name == 'TileMap':
			queue_free()
