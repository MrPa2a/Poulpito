extends CanvasLayer

@onready var button_sound_play = $TouchScreenButtonSoundPlay
@onready var button_sound_mute = $TouchScreenButtonSoundMute

@onready var full_screen_container = %FullScreenContainer

@onready var shoot_wrapper_button = %ShootWrapperButton
@onready var shield_wrapper_button = %ShieldWrapperButton
@onready var dash_wrapper_button = %DashWrapperButton
@onready var magnet_wrapper_button = %MagnetWrapperButton

@onready var jump_button = %JumpButton

@onready var fade_control = $FullScreenContainer/FadeControl

var master_bus = AudioServer.get_bus_index("Master")

var actual_y_size = null

# Called when the node enters the scene tree for the first time.
func _ready():
	if GameVariables.gamemode == "spelless":
		dash_wrapper_button.visible = false
		shield_wrapper_button.visible = false
		shoot_wrapper_button.visible = false
		magnet_wrapper_button.visible = false
	elif GameVariables.gamemode == "adventure":
		full_screen_container.modulate = Color(1, 1, 1, GameVariables.spellbar_opacity_value/100)
	
	fade_control.get_node("AnimationPlayer").play("fade_out")
	process_mode = Node.PROCESS_MODE_ALWAYS
	actual_y_size = full_screen_container.size.y
	set_spellbar_and_jump_position()
	mute_sound(GameVariables.muted)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if actual_y_size != full_screen_container.size.y:
		actual_y_size = full_screen_container.size.y
		set_spellbar_and_jump_position()
	# hande icon refresh display if settings has change
	if GameVariables.muted == false && button_sound_mute.visible:
		mute_sound(false)
	if GameVariables.muted == true && button_sound_play.visible:
		mute_sound(true)
	if GameVariables.gamemode == "adventure":
		full_screen_container.modulate = Color(1, 1, 1, GameVariables.spellbar_opacity_value/100)
	
	
func set_spellbar_and_jump_position():
	var y_pos = full_screen_container.size.y - 190
	shoot_wrapper_button.position.y = y_pos
	shield_wrapper_button.position.y = y_pos
	dash_wrapper_button.position.y = y_pos
	magnet_wrapper_button.position.y = y_pos
	jump_button.scale.y = y_pos - (110 if GameVariables.gamemode != "spelless" else -80)


func _on_touch_screen_button_pause_pressed():
	print("pause!")
	get_tree().paused = true
	get_tree().get_nodes_in_group("ui_screens")[1].visible = true


func mute_sound(mute: bool):
	if mute:
		button_sound_play.visible = false
		button_sound_mute.visible = true
		AudioServer.set_bus_mute(master_bus, true)
	else:
		button_sound_play.visible = true
		button_sound_mute.visible = false
		AudioServer.set_bus_mute(master_bus, false)


func _on_touch_screen_button_sound_play_pressed():
	mute_sound(true)
	GameVariables.muted = true
	GameVariables.save_settings()


func _on_touch_screen_button_sound_mute_pressed():
	mute_sound(false)
	GameVariables.muted = false
	GameVariables.save_settings()
