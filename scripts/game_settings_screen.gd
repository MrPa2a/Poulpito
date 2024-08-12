extends CanvasLayer

@onready var close_button = %CloseButton

@onready var username_edit = %UsernameEdit

@onready var play_sound_button = %PlaySoundButton
@onready var mute_sound_button = %MuteSoundButton
var music_bus = AudioServer.get_bus_index("Master")

@onready var music_slider = %MusicSlider
@onready var effects_slider = %EffectsSlider

func _ready():
	username_edit.text = GameVariables.player_name
	mute_sound(GameVariables.muted)
	

func _on_close_button_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu_screen.tscn")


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
	

func mute_sound(mute: bool):
	if mute:
		play_sound_button.visible = false
		mute_sound_button.visible = true
		AudioServer.set_bus_mute(music_bus, true)
	else:
		play_sound_button.visible = true
		mute_sound_button.visible = false
		AudioServer.set_bus_mute(music_bus, false)


func _on_music_slider_drag_ended(value_changed):
	pass # Replace with function body.


func _on_effects_slider_drag_ended(value_changed):
	pass # Replace with function body.
