extends Node2D

var speed = 550
var dead = false

var first_anim = true;

@onready var hitbox = $Hitbox
@onready var killzone = $Killzone

@onready var animated_sprite = $AnimatedSprite2D

func _physics_process(delta):
	# detect weapons overlapping enemies
	var nodes = hitbox.get_overlapping_areas()
	for node in nodes:
		# if there is a weapon in area and body not already dead
		if node.is_in_group("weapons") && !dead:
			play_death(node)


func play_death(node = null):
	dead = true
	if killzone != null:
		if node != null:
			killzone.get_child(1).disabled = true
		else:
			killzone.queue_free()
	if node != null && (node.name != "Shield" || node.is_upgraded_shield == false):
		node.queue_free()
	animated_sprite.stop()
	animated_sprite.play("hit")


func _on_animated_sprite_2d_animation_finished():
	if first_anim && dead:
		animated_sprite.play("death")
		first_anim = false
	elif dead:
		animated_sprite.visible = false
	else:
		animated_sprite.play("idle")
