extends CanvasLayer

@onready var control = $Control
@onready var fade_control = $Control/FadeControl
@onready var fade_timer = $Control/FadeControl/FadeTimer

@onready var full_screen_container = %FullScreenContainer

@onready var game_settings_screen = %GameSettingsScreen

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_resume_button_pressed():
	get_tree().paused = false
	get_tree().get_nodes_in_group("ui_screens")[1].visible = false


func _on_quit_button_pressed():
	GameVariables.save_score()
	# send analytics
	CustomAnalytics.new_played_game()
	get_tree().paused = false
	control.show()
	fade_control.show()
	fade_timer.start()
	fade_control.get_node("AnimationPlayer").play("fade_in")


func _on_restart_button_pressed():
	# send analytics
	CustomAnalytics.new_played_game()
	
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_fade_timer_timeout():
	get_tree().change_scene_to_file("res://scenes/main_menu_screen.tscn")


func _on_settings_button_pressed():
	GameVariables.previous_scene = "res://scenes/game_pause_screen.tscn"
	game_settings_screen.visible = true
	visible = false


func _on_game_settings_screen_close_settings():
	game_settings_screen.visible = false
	visible = true
