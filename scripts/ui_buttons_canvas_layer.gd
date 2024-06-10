extends CanvasLayer

@onready var button_sound_play = $TouchScreenButtonSoundPlay
@onready var button_sound_mute = $TouchScreenButtonSoundMute

var music_bus = AudioServer.get_bus_index("Master")

# Called when the node enters the scene tree for the first time.
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_touch_screen_button_pause_pressed():
	print("pause!")
	get_tree().paused = true
	get_tree().get_nodes_in_group("ui_screens")[1].visible = true


func _on_touch_screen_button_sound_play_pressed():
	button_sound_play.visible = false
	button_sound_mute.visible = true
	AudioServer.set_bus_mute(music_bus, true)


func _on_touch_screen_button_sound_mute_pressed():
	button_sound_play.visible = true
	button_sound_mute.visible = false
	AudioServer.set_bus_mute(music_bus, false)
