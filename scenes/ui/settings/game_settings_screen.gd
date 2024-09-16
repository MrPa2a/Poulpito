extends CanvasLayer

@onready var close_button = %CloseButton

@onready var username_edit = %UsernameEdit

@onready var play_sound_button = %PlaySoundButton
@onready var mute_sound_button = %MuteSoundButton

@onready var music_slider = %MusicSlider as HSlider
@onready var effects_slider = %EffectsSlider as HSlider
@onready var opacity_slider = %OpacitySlider

@onready var music_volume_lbl = %MusicVolumeLbl
@onready var effect_volume_lbl = %EffectVolumeLbl
@onready var opacity_lbl = %OpacityLbl

signal close_settings

var master_bus = GameVariables.master_bus
var music_bus = GameVariables.music_bus
var effects_bus = GameVariables.effects_bus

var new_name = '';

func _ready():
	var music_bus_value = GameVariables.music_bus_value
	var effect_bus_value = GameVariables.effect_bus_value
	var spellbar_opacity_value = GameVariables.spellbar_opacity_value
	
	mute_sound(GameVariables.muted)
	handle_music_bus_volume(music_bus, music_bus_value)
	handle_music_bus_volume(effects_bus, effect_bus_value)
	music_slider.set_value_no_signal(music_bus_value)
	effects_slider.set_value_no_signal(effect_bus_value)
	opacity_slider.set_value_no_signal(spellbar_opacity_value)
	music_volume_lbl.text = str(music_bus_value)
	effect_volume_lbl.text = str(effect_bus_value)
	opacity_lbl.text = str(spellbar_opacity_value)
	username_edit.text = GameVariables.player_name

func _process(delta):
	# update mute buttons display if changed from game buttons
	if visible :
		if GameVariables.muted == false && mute_sound_button.visible:
			mute_sound(false)
		if GameVariables.muted == true && play_sound_button.visible:
			mute_sound(true)

func _on_close_button_pressed():
	if GameVariables.player_name != new_name && new_name != '':
		GameVariables.player_name = new_name
		#CustomAnalytics.update_player_name()
	GameVariables.save_settings()
	if GameVariables.previous_scene.contains("main_menu"):
		get_tree().change_scene_to_file(GameVariables.previous_scene)
	else:
		close_settings.emit()


func _on_username_edit_text_changed(new_text):
	new_name = new_text


func _on_play_sound_button_pressed():
	mute_sound(true)
	GameVariables.muted = true
	GameVariables.save_settings()


func _on_mute_sound_button_pressed():
	mute_sound(false)
	GameVariables.muted = false
	GameVariables.save_settings()


func _on_music_slider_value_changed(value):
	handle_music_bus_volume(music_bus, value)
	music_volume_lbl.text = str(value)
	GameVariables.music_bus_value = value


func _on_effects_slider_value_changed(value):
	handle_music_bus_volume(effects_bus, value)
	effect_volume_lbl.text = str(value)
	GameVariables.effect_bus_value = value
	

func mute_sound(mute: bool):
	if mute:
		play_sound_button.visible = false
		mute_sound_button.visible = true
		AudioServer.set_bus_mute(master_bus, true)
	else:
		play_sound_button.visible = true
		mute_sound_button.visible = false
		AudioServer.set_bus_mute(master_bus, false)


func handle_music_bus_volume(bus, value):
	GameVariables.apply_sound_setting(bus, value)


func _on_opacity_slider_value_changed(value):
	opacity_lbl.text = str(value)
	GameVariables.spellbar_opacity_value = value
