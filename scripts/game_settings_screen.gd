extends CanvasLayer

@onready var close_button = %CloseButton

@onready var username_edit = %UsernameEdit

@onready var play_sound_button = %PlaySoundButton
@onready var mute_sound_button = %MuteSoundButton

signal close_settings

var master_bus = AudioServer.get_bus_index("Master")
var music_bus = AudioServer.get_bus_index("Music")
var effects_bus = AudioServer.get_bus_index("Effects")

@onready var music_slider = %MusicSlider as HSlider
@onready var effects_slider = %EffectsSlider as HSlider

func _ready():
	username_edit.text = GameVariables.player_name
	
	mute_sound(GameVariables.muted)
	
	var music_bus_value = GameVariables.music_bus_value
	var effect_bus_value = GameVariables.effect_bus_value
	handle_music_bus_volume(music_bus, music_bus_value)
	handle_music_bus_volume(effects_bus, effect_bus_value)
	music_slider.set_value_no_signal(music_bus_value)
	effects_slider.set_value_no_signal(effect_bus_value)
	

func _on_close_button_pressed():
	if GameVariables.previous_scene.contains("main_menu"):
		get_tree().change_scene_to_file(GameVariables.previous_scene)
	else:
		close_settings.emit()


func _on_username_edit_text_changed(new_text):
	GameVariables.player_name = username_edit.text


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
	GameVariables.music_bus_value = value


func _on_effects_slider_value_changed(value):
	handle_music_bus_volume(effects_bus, value)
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
	if (value > 0):
		var db_value = lerp(-30, 0, value / 100.0)
		AudioServer.set_bus_mute(bus, false)
		AudioServer.set_bus_volume_db(bus, db_value)
	else:
		AudioServer.set_bus_mute(bus, true)
