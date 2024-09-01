extends Node2D

var speed = 550
var dead = false

var first_anim = true;

var is_on_screen = false;

@onready var hitbox = $Hitbox
@onready var killzone = $Killzone
@onready var hitmarker = $Hitmarker

@onready var animated_sprite = $AnimatedSprite2D
@onready var visible_on_screen_notifier_2d = $VisibleOnScreenNotifier2D


func _physics_process(delta):
	print("is on screen ? ", is_on_screen)
	# detect weapons overlapping enemies
	if is_instance_valid(hitbox):
		var nodes = hitbox.get_overlapping_areas()
		for node in nodes:
			# if there is a weapon overlapping and enemie not already dead
			if node.is_in_group("weapons") && not dead:
				play_death(node)
				break


func play_death(node = null):
	dead = true
	# get rid of killzone and hitbox to let anim run before queueing free
	if hitbox != null:
		hitbox.queue_free()
	if killzone != null:
		killzone.queue_free()
	# if node is upgraded shield don't get rid of it
	if node != null && (node.name != "Shield" || not node.is_upgraded_shield):
		node.queue_free()
	# start get hit animation
	animated_sprite.stop()
	animated_sprite.play("hit")
	# if node is null, it's coming from a nuke, we don't play the sound to avoid interferance
	if node != null:
		hitmarker.play()


func _on_animated_sprite_2d_animation_finished():
	# when hit animation finish
	if first_anim && dead:
		animated_sprite.play("death")
		first_anim = false
	# when dead animation finish
	elif dead:
		# get rid of the mob
		queue_free()
	else:
		animated_sprite.play("idle")


func _on_visible_on_screen_notifier_2d_screen_entered():
	is_on_screen = true


func _on_visible_on_screen_notifier_2d_screen_exited():
	is_on_screen = false
