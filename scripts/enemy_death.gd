extends Node2D

var speed = 550
var dead = false

@onready var hitbox = $Hitbox
@onready var killzone = $Killzone

@onready var animated_sprite = $AnimatedSprite2D

func _physics_process(delta):
	# detect weapons overlapping enemies
	var nodes = hitbox.get_overlapping_areas()
	for node in nodes:
		# if there is a weapon in area and body not already dead
		if node.is_in_group("weapons") && !dead:
			dead = true
			node.queue_free()
			if killzone != null:
				killzone.get_child(1).disabled = true
			animated_sprite.stop()
			animated_sprite.play("death")

func _on_animated_sprite_2d_animation_finished():
	animated_sprite.visible = false
