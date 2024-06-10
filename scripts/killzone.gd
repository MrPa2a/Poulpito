extends Area2D

@onready var timer = $Timer
var jump_input_events

var global_body

func _on_body_entered(body):
	# only applies for player
	if !body.is_in_group("player"):
		return
		
	# only applies if no shield
	if body.get_node("Shield"):
		#wait and remove shield if had one
		await get_tree().create_timer(0.3).timeout
		body.get_node("Shield").queue_free()
		return
	
	get_tree().get_first_node_in_group("ui_buttons").queue_free()
		
	global_body = body
	
	# remove jump action
	jump_input_events = InputMap.action_get_events("jump")
	InputMap.action_erase_events("jump")
	var sound_effect = get_parent().get_node("SoundEffect")
	if sound_effect:
		sound_effect.play()
	
	print("You died !")
	Engine.time_scale = 0.5
	
	# remove player physics
	body.get_node("CollisionShape2D").queue_free()
	body.get_node("RayCastRight").queue_free()
	body.get_node("RayCastLeft").queue_free()
	
	#handle animation
	var animated_sprite = body.get_node("AnimatedSprite2D")
	animated_sprite.stop()
	animated_sprite.play("death")
	
	timer.start()

func _on_timer_timeout():
	# remove player from scene
	if global_body:
		global_body.queue_free()
		
	timer.stop()
	
	# add jump action
	for input_event in jump_input_events:
		InputMap.action_add_event("jump", input_event)
		
	Engine.time_scale = 1.0
		
	get_tree().get_nodes_in_group("ui_screens")[0].visible = true
