extends Area2D

func _on_body_entered(body):
	
	# only applies for player
	if !body.is_in_group("player") || body.invulne:
		return
		
	# not apply if has shield
	if body.has_node("Shield"):
		#wait and remove shield if still had one
		await get_tree().create_timer(0.2).timeout
		if body.has_node("Shield") && !body.is_upgraded_shield:
			body.get_node("Shield").queue_free()
			body.trigger_invulne()
		return
	
	
	# play enemy kill sound
	var sound_effect = get_parent().get_node("SoundEffect")
	if sound_effect:
		sound_effect.play()
	
	# play enemy kill anim if self is mob else hide
	var enemy_sprite = get_parent().get_node("AnimatedSprite2D")
	if enemy_sprite && (not get_parent().is_in_group("projectile") && not is_in_group("projectile")):
		enemy_sprite.play("attack")
	elif not is_in_group("map_protection"):
		get_parent().get_node("AnimatedSprite2D").hide()
	
	if GameVariables.gamemode == "adventure":
		GameVariables.adventure_health -= 1
		var animated_sprite = body.get_node("AnimatedSprite2D")
		animated_sprite.stop()
		animated_sprite.play("hit")
		await get_tree().create_timer(0.2).timeout
		if GameVariables.adventure_health > 0:
			return
	
	GameVariables.has_died = true
	print("You died !")
	Engine.time_scale = 0.5
	
	# remove player physics
	var collision_shape = body.get_node("CollisionShape2D")
	if collision_shape != null :
		collision_shape.queue_free()

	var ray_cast = body.get_node("RayCastRight")
	if ray_cast != null :
		ray_cast.queue_free()
	
	# remove ui buttons
	get_tree().get_first_node_in_group("ui_buttons").queue_free()
	
	# handle animation
	var animated_sprite = body.get_node("AnimatedSprite2D")
	animated_sprite.stop()
	animated_sprite.play("death")
	
	body.dead_anim_timer.start()
	body.octopus_died.emit()
