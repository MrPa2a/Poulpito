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
			break


func play_death(node = null):
	dead = true
	if killzone != null:
		# don't get rid of the killzone as it created side effects
		if node != null:
			killzone.get_child(1).disabled = true
			hitbox.get_child(0).disabled = true
		# in case it's comming from a nuke, no direct node is overlapped
		else:
			killzone.queue_free()
	# if node is upgraded shield don't get rid of it
	if node != null && (node.name != "Shield" || not node.is_upgraded_shield):
		node.queue_free()
	animated_sprite.stop()
	animated_sprite.play("hit")


func _on_animated_sprite_2d_animation_finished():
	# when hit animation finish
	if first_anim && dead:
		animated_sprite.play("death")
		first_anim = false
	# when dead animation finish
	elif dead:
		animated_sprite.visible = false
	else:
		animated_sprite.play("idle")
