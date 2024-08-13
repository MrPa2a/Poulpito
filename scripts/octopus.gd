extends CharacterBody2D

const SPEED = 70.0
const JUMP_VELOCITY = -120.0
var gravity = 200

signal octopus_started
signal octopus_collided

var started = false
var direction = 1
var upgrade_spell = false
var invulne = false

var button_transparent_overlay = null;
var button_transparent_overlay_variant = null;

var shoot_on_cd = false
var shoot_timer : Timer
var remaining_shoot = 1
var upgraded_shoot = false
var shoot_on_buffer = false
var buffer_shoot_timer : Timer

var shield_on_cd = false
var shield_timer : Timer
var is_upgraded_shield = false

var dash_on_cd = false
var dash_timer : Timer
var upgraded_dash_timer : Timer
var is_moving_up = false

var magnet_on_cd = false
var magnet_timer : Timer
var buffer_sprite_scale
var buffer_collision_scale
var buffer_magnet_speed

var progress_bars
var buffer_bars

@onready var ray_cast_right = $RayCastRight
@onready var ray_cast_left = $RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D

@onready var jelly_manager = %JellyManager
@onready var octopus = %Octopus
@onready var game_manager = %GameManager
@onready var marker_2d = $Marker2D
@onready var water_jump_sound = $WaterJumpSound
@onready var dash_sound = $DashSound

@onready var dead_anim_timer = $DeadAnimTimer

@onready var shoot_button = get_tree().get_nodes_in_group("spell_buttons")[0]
@onready var shield_button = get_tree().get_nodes_in_group("spell_buttons")[1]
@onready var dash_button = get_tree().get_nodes_in_group("spell_buttons")[2]
@onready var magnet_button = get_tree().get_nodes_in_group("spell_buttons")[3]

@onready var amo_1 = get_tree().get_nodes_in_group("cooldown_icons")[0]
@onready var amo_2 = get_tree().get_nodes_in_group("cooldown_icons")[1]
@onready var amo_3 = get_tree().get_nodes_in_group("cooldown_icons")[2]

const BULLET = preload("res://scenes/bullet.tscn")
const SHIELD = preload("res://scenes/shield.tscn")
const MAGNET = preload("res://scenes/magnet.tscn")

const TRANSPARENT_BLACK_BACKGROUND = preload("res://assets/background/transparent_black_background.png")
const TRANSPARENT_WHITE_BACKGROUND = preload("res://assets/background/transparent_white_background.png")
const BUBBLE_INK = preload("res://assets/sprites/bullet/bubble_ink.png")


func _ready():
	# handle spell timers
	shoot_timer = Timer.new()
	shoot_timer.wait_time = GameVariables.SHOOT_CD
	shoot_timer.one_shot = true
	shoot_timer.timeout.connect(on_shoot_cd_timeout)
	add_child(shoot_timer)
	
	shield_timer = Timer.new()
	shield_timer.wait_time = GameVariables.SHIELD_CD
	shield_timer.one_shot = true
	shield_timer.timeout.connect(on_shield_cd_timeout)
	add_child(shield_timer)
	
	dash_timer = Timer.new()
	dash_timer.wait_time = GameVariables.DASH_CD
	dash_timer.one_shot = true
	dash_timer.timeout.connect(on_dash_cd_timeout)
	add_child(dash_timer)
	
	magnet_timer = Timer.new()
	magnet_timer.wait_time = GameVariables.MAGNET_CD
	magnet_timer.one_shot = true
	magnet_timer.timeout.connect(on_magnet_cd_timeout)
	add_child(magnet_timer)
	
	# handle buffer timer
	buffer_shoot_timer = Timer.new()
	buffer_shoot_timer.wait_time = GameVariables.SHOOT_BUFFER
	buffer_shoot_timer.one_shot = true
	buffer_shoot_timer.timeout.connect(on_buffer_shoot_cd_timeout)
	add_child(buffer_shoot_timer)
	
	upgraded_dash_timer = Timer.new()
	upgraded_dash_timer.wait_time = 3
	upgraded_dash_timer.one_shot = true
	upgraded_dash_timer.timeout.connect(on_upgraded_dash_timeout)
	add_child(upgraded_dash_timer)
	
	# handle black transparent texture
	button_transparent_overlay = TRANSPARENT_BLACK_BACKGROUND
	button_transparent_overlay_variant = TRANSPARENT_WHITE_BACKGROUND
	
	shoot_button.get_node('TextureButton').texture_normal = null
	shield_button.get_node('TextureButton').texture_normal = null
	dash_button.get_node('TextureButton').texture_normal = null
	magnet_button.get_node('TextureButton').texture_normal = null
	display_upgrade_icon(false)
	
	# handle spells texture in spell bar
	progress_bars = get_tree().get_nodes_in_group("cooldown_bars")
	progress_bars[0].texture_progress = shoot_button.texture_normal
	progress_bars[0].value = 0
	progress_bars[1].texture_progress = shield_button.texture_normal
	progress_bars[1].value = 0
	progress_bars[2].texture_progress = dash_button.texture_normal
	progress_bars[2].value = 0
	progress_bars[3].texture_progress = magnet_button.texture_normal
	progress_bars[3].value = 0
	
	# handle spells texture in buffer bar
	buffer_bars = get_tree().get_nodes_in_group("buffer_bars")
	buffer_bars[0].texture_progress = shoot_button.texture_normal
	buffer_bars[0].value = 0
	
	# handle shoot indicator
	display_shoot_amo(false, false, false)


func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor() && started:
		velocity.y += gravity * delta
		
	if upgrade_spell:
		display_upgrade_icon(true)
		
	if shoot_on_cd:
		display_shoot_amo(false, false, false)
		
	# Handle wall collision
	if ray_cast_right == null :
		return
	if ray_cast_right.is_colliding() && not GameVariables.has_died:
		direction *= -1
		scale.x *= -1
		velocity.x = direction * SPEED
		gravity = 200
		octopus_collided.emit(direction)

	# Handle jump.
	if Input.is_action_just_pressed("jump") && not GameVariables.has_died:
		if started == false:
			octopus_started.emit()
			started = true
		gravity = 200
		animated_sprite.stop()
		animated_sprite.play("jump")
		water_jump_sound.play()
		velocity.y = JUMP_VELOCITY
		velocity.x = direction * SPEED
		if is_moving_up:
			handle_upgraded_dash_end(true)
		
	# Handle shoot
	if started && Input.is_action_just_pressed("shoot") && !shoot_on_cd && !shoot_on_buffer && not GameVariables.has_died:
		if direction == -1:
			marker_2d.rotation_degrees = 180
		if direction == 1:
			marker_2d.rotation_degrees = 0
		
		if upgrade_spell == true:
			remaining_shoot = 3
			upgraded_shoot = true
			upgrade_spell = false
			display_upgrade_icon(false)
		
		shoot(direction, upgraded_shoot)
		
		if remaining_shoot > 0:
			buffer_shoot_timer.start()
			shoot_on_buffer = true
		
		if remaining_shoot == 2 && upgraded_shoot && !shoot_on_cd:
			display_shoot_amo(true, true, false)
		elif remaining_shoot == 1 && upgraded_shoot && !shoot_on_cd:
			display_shoot_amo(true, false, false)
		elif remaining_shoot == 0:
			upgraded_shoot = false
			shoot_on_cd = true
			display_shoot_amo(false, false, false)
			shoot_timer.start()
			shoot_button.get_node('TextureButton').texture_normal = button_transparent_overlay
			shoot_button.get_node('TextureButton').modulate = Color(0.156863, 0.156863, 0.156863, 0.666667)
			remaining_shoot = 1
			
	# Handle shield
	if started && Input.is_action_just_pressed("shield") && !shield_on_cd && not GameVariables.has_died:
		if !has_node("Shield"):
			var shield = SHIELD.instantiate()
			
			if upgrade_spell == true:
				display_shoot_amo(false, false, false)
				upgrade_spell = false
				is_upgraded_shield = true
				shield.add_to_group("weapons")
				shield.is_upgraded_shield = true
				shield.get_node("Sprite2D").texture = BUBBLE_INK
				display_upgrade_icon(false)
			
			add_child(shield)
			shield_on_cd = true
			shield_timer.start()
			shield_button.get_node('TextureButton').texture_normal = button_transparent_overlay
			shield_button.get_node('TextureButton').modulate = Color(0.156863, 0.156863, 0.156863, 0.666667)
	
	# Handle dash
	if started && Input.is_action_just_pressed("dash") && !dash_on_cd && not GameVariables.has_died:
		dash_sound.play()
		if upgrade_spell == true:
			animated_sprite.play("stop")
			display_shoot_amo(false, false, false)
			upgrade_spell = false
			display_upgrade_icon(false)
			
			upgraded_dash_timer.start()
			is_moving_up = true
			gravity = 0
			velocity.y = -1 * SPEED / 3
			velocity.x = 0
			dash_button.get_node('TextureButton').texture_normal = button_transparent_overlay_variant
			dash_button.get_node('TextureButton').modulate =  Color(1, 1, 1, 1)
		elif is_moving_up:
			handle_upgraded_dash_end()
		else:
			animated_sprite.play("dash")
			gravity = 0
			velocity.y = 0
			velocity.x = direction * SPEED * 3
			dash_on_cd = true
			dash_timer.start()
			dash_button.get_node('TextureButton').texture_normal = button_transparent_overlay
			dash_button.get_node('TextureButton').modulate = Color(0.156863, 0.156863, 0.156863, 0.666667)
			
	# Handle magnet
	if started && Input.is_action_just_pressed("magnet") && !magnet_on_cd && not GameVariables.has_died:
		if !has_node("Magnet"):
			var magnet = MAGNET.instantiate()
			if upgrade_spell == true:
				display_shoot_amo(false, false, false)
				upgrade_spell = false
				display_upgrade_icon(false)
				buffer_sprite_scale = magnet.get_node('AnimatedSprite2D2').scale.y
				buffer_collision_scale = magnet.get_node('CollisionShape2D2').scale.y
				buffer_magnet_speed = magnet.magnet_speed
				magnet.get_node('AnimatedSprite2D2').scale.y = buffer_sprite_scale + 1
				magnet.get_node('AnimatedSprite2D2').scale.x = buffer_sprite_scale + 1
				magnet.get_node('CollisionShape2D2').scale.y = buffer_collision_scale + 1
				magnet.get_node('CollisionShape2D2').scale.x = buffer_collision_scale + 1
				magnet.magnet_speed = buffer_magnet_speed / 1.5
				
			add_child(magnet)
			magnet_on_cd = true
			magnet_timer.start()
			magnet_button.get_node('TextureButton').texture_normal = button_transparent_overlay
			magnet_button.get_node('TextureButton').modulate = Color(0.156863, 0.156863, 0.156863, 0.666667)
	
	# Handle cooldown display
	var labels = get_tree().get_nodes_in_group("cooldown_labels")
	var currTimer = null
	var currBar = null
	var currCD = null
	for label in labels:
		var index = labels.find(label)
		currBar = progress_bars[index]
		match label.name:
			"ShootButtonLabel":
				currTimer = shoot_timer
				currCD = GameVariables.SHOOT_CD
			"ShieldButtonLabel":
				currTimer = shield_timer
				currCD = GameVariables.SHIELD_CD
			"DashButtonLabel":
				currTimer = dash_timer
				currCD = GameVariables.DASH_CD
			"MagnetButtonLabel":
				currTimer = magnet_timer
				currCD = GameVariables.MAGNET_CD
		if currTimer && currTimer.time_left > 0:
			label.text = str(int(currTimer.time_left + 1))
			currBar.value = int((currTimer.time_left / currCD) * 100)
		else:
			label.text = ''
	
	#handle buffer display
	var buffers = get_tree().get_nodes_in_group("buffer_bars")
	var currBufferTimer = null
	var currBufferBar = null
	var currBufferCD = null
	for buffer in buffers:
		var index = buffers.find(buffer)
		currBufferBar = buffer_bars[index]
		match buffer.name:
			"ShootBufferBar":
				currBufferTimer = buffer_shoot_timer
				currBufferCD = GameVariables.SHOOT_BUFFER
		if currBufferTimer && currBufferTimer.time_left > 0:
			currBufferBar.value = int((currBufferTimer.time_left / currBufferCD) * 100)
	
	move_and_slide()


func _on_animated_sprite_2d_animation_finished():
	animated_sprite.play("fall")


func shoot(direction, is_upgraded = false):
	var shoots = 1
	if is_upgraded :
		shoots = 3
	for index in range(shoots):
		var bullet = BULLET.instantiate()
		if direction == -1:
			bullet.get_node("Sprite2D").flip_v = true
		marker_2d.position = octopus.position
		# slight shift of bullet spawn pos
		marker_2d.position.x += direction * 10
		owner.add_child(bullet)
		print(index)
		if index == 1:
			marker_2d.rotation = 0.3 if direction == 1 else 3.14159 + 0.3
		if index == 2:
			marker_2d.rotation = -0.3 if direction == 1 else 3.14159 - 0.3
		bullet.transform = marker_2d.transform
	remaining_shoot -= 1


func on_buffer_shoot_cd_timeout():
	shoot_on_buffer = false
	buffer_shoot_timer.stop()
	buffer_bars[0].value = 0
	shoot_button.get_node("TextureButton").texture_normal = null


func on_upgraded_dash_timeout():
	if is_moving_up:
		handle_upgraded_dash_end()


func handle_upgraded_dash_end(by_jump = false):
	is_moving_up = false
	gravity = 200
	# in case it's the second part of the upgraded dash (move down)
	if not by_jump:
		velocity.x = 0
		velocity.y = 0
	dash_on_cd = true
	dash_timer.start()
	dash_button.get_node('TextureButton').texture_normal = button_transparent_overlay
	dash_button.get_node('TextureButton').modulate = Color(0.156863, 0.156863, 0.156863, 0.666667)


func on_shoot_cd_timeout():
	reset_shoot_cd()


func reset_shoot_cd():
	shoot_on_cd = false
	shoot_timer.stop()
	progress_bars[0].value = 0
	shoot_button.get_node("TextureButton").texture_normal = null


func on_shield_cd_timeout():
	is_upgraded_shield = false
	reset_shield_cooldown()


func reset_shield_cooldown():
	shield_on_cd = false
	shield_timer.stop()
	progress_bars[1].value = 0
	shield_button.get_node("TextureButton").texture_normal = null


func on_dash_cd_timeout():
	reset_dash_cooldown()


func reset_dash_cooldown():
	dash_on_cd = false
	dash_timer.stop()
	progress_bars[2].value = 0
	dash_button.get_node("TextureButton").texture_normal = null


func on_magnet_cd_timeout():
	reset_magnet_cooldown()


func reset_magnet_cooldown():
	print('reset magnet octopus')
	magnet_on_cd = false
	magnet_timer.stop()
	progress_bars[3].value = 0
	magnet_button.get_node("TextureButton").texture_normal = null


func reset_all_cooldown():
	reset_shoot_cd()
	reset_shield_cooldown()
	reset_dash_cooldown()
	reset_magnet_cooldown()


func display_shoot_amo(amoOneVisibility, amoTwoVisibility, amoThreeVisibility):
	amo_1.visible = amoOneVisibility
	amo_2.visible = amoTwoVisibility
	amo_3.visible = amoThreeVisibility


func display_upgrade_icon(isDisplay):
	shoot_button.get_node('SpellBuffed').visible = isDisplay
	shield_button.get_node('SpellBuffed').visible = isDisplay
	dash_button.get_node('SpellBuffed').visible = isDisplay
	magnet_button.get_node('SpellBuffed').visible = isDisplay
	if isDisplay:
		display_shoot_amo(true, true, true)


func trigger_invulne():
	invulne = true;
	#await get_tree().create_timer(0.2).timeout
	invulne = false;


func _on_dead_anim_timer_timeout():
	dead_anim_timer.stop()
		
	Engine.time_scale = 1.0

	get_tree().get_nodes_in_group("ui_screens")[0].visible = true
	
	# remove player from scene
	queue_free()
