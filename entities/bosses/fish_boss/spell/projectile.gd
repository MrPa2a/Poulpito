extends Node2D

@export var speed: float = 200.0
var direction: Vector2 = Vector2.ZERO

@onready var killzone = $Killzone

func _ready():
	pass

func _process(delta: float):
	if direction != Vector2.ZERO:
		position += direction * speed * delta
		
	# remove bullet if it hits tilemap
	for overlap_area in killzone.get_overlapping_bodies():
		if overlap_area.name == 'TileMap':
			queue_free()

