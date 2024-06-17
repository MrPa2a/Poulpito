extends CharacterBody2D

const SPEED = 70.0
const JUMP_VELOCITY = -120.0
var gravity = 200

var started = false
var direction = 1

var button_transparent_overlay = null;

var shoot_on_cd = false
var shoot_timer : Timer

var shield_on_cd = false
var shield_timer : Timer

var dash_on_cd = false
var dash_timer : Timer

var magnet_on_cd = false
var magnet_timer : Timer

var progress_bars

@onready var ray_cast_right = $RayCastRight
@onready var ray_cast_left = $RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D

@onready var jelly_manager = %JellyManager
@onready var octopus = %Octopus
@onready var game_manager = %GameManager
@onready var marker_2d = $Marker2D
@onready var water_jump_sound = $WaterJumpSound
@onready var dash_sound = $DashSound

@onready var shoot_button = %ShootButton
@onready var shield_button = %ShieldButton
@onready var dash_button = %DashButton
@onready var magnet_button = %MagnetButton

const BULLET = preload("res://scenes/bullet.tscn")
const SHIELD = preload("res://scenes/shield.tscn")
const MAGNET = preload("res://scenes/magnet.tscn")

const TRANSPARENT_BLACK_BACKGROUND = preload("res://assets/background/transparent_black_background.png")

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
	
	# handle black transparent texture
	button_transparent_overlay = TRANSPARENT_BLACK_BACKGROUND
	
	shoot_button.get_node('TextureButton').texture_normal = null
	shield_button.get_node('TextureButton').texture_normal = null
	dash_button.get_node('TextureButton').texture_normal = null
	magnet_button.get_node('TextureButton').texture_normal = null
	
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

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor() && started:
		velocity.y += gravity * delta
		
	# Handle wall collision
	if ray_cast_right == null :
		return
	if ray_cast_right.is_colliding() && not GameVariables.has_died:
		direction *= -1
		scale.x *= -1
		velocity.x = direction * SPEED
		gravity = 200
		game_manager.update_jelly_number()
		jelly_manager.clear_and_generate_jellies(direction, game_manager.nb_jellies)

	# Handle jump.
	if Input.is_action_just_pressed("jump") && not GameVariables.has_died:
		started = true
		gravity = 200
		animated_sprite.stop()
		animated_sprite.play("jump")
		water_jump_sound.play()
		velocity.y = JUMP_VELOCITY
		velocity.x = direction * SPEED
		
	# Handle shoot
	if started && Input.is_action_just_pressed("shoot") && !shoot_on_cd && not GameVariables.has_died:
		if direction == -1:
			marker_2d.rotation_degrees = 180
		if direction == 1:
			marker_2d.rotation_degrees = 0
		shoot(direction)
		shoot_on_cd = true
		shoot_timer.start()
		shoot_button.get_node('TextureButton').texture_normal = button_transparent_overlay
			
	# Handle shield
	if started && Input.is_action_just_pressed("shield") && !shield_on_cd && not GameVariables.has_died:
		if !has_node("Shield"):
			var shield = SHIELD.instantiate()
			add_child(shield)
			shield_on_cd = true
			shield_timer.start()
			shield_button.get_node('TextureButton').texture_normal = button_transparent_overlay
	
	# Handle dash
	if started && Input.is_action_just_pressed("dash") && !dash_on_cd && not GameVariables.has_died:
		animated_sprite.play("dash")
		dash_sound.play()
		gravity = 0
		velocity.y = 0
		velocity.x = direction * SPEED * 3
		dash_on_cd = true
		dash_timer.start()
		dash_button.get_node('TextureButton').texture_normal = button_transparent_overlay
			
	# Handle magnet
	if started && Input.is_action_just_pressed("magnet") && !magnet_on_cd && not GameVariables.has_died:
		if !has_node("Magnet"):
			var magnet = MAGNET.instantiate()
			add_child(magnet)
			magnet_on_cd = true
			magnet_timer.start()
			magnet_button.get_node('TextureButton').texture_normal = button_transparent_overlay
	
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

	move_and_slide()

func _on_animated_sprite_2d_animation_finished():
	animated_sprite.play("fall")
	
func shoot(direction):
	var bullet = BULLET.instantiate()
	if direction == -1:
		bullet.get_node("Sprite2D").flip_v = true
	marker_2d.position = octopus.position
	owner.add_child(bullet)
	bullet.transform = marker_2d.transform

func on_shoot_cd_timeout():
	reset_shoot_cd()

func reset_shoot_cd():
	shoot_on_cd = false
	shoot_timer.stop()
	progress_bars[0].value = 0
	shoot_button.get_node("TextureButton").texture_normal = null
	
func on_shield_cd_timeout():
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
