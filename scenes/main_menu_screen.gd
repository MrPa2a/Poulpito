extends CanvasLayer

@onready var fade_control = $Container/FadeControl
@onready var fade_timer = $Container/FadeControl/FadeTimer
@onready var leaderboard_ui = %LeaderboardUI

@onready var main_buttons_container = %MainButtonsContainer
@onready var play_buttons_container = %PlayButtonsContainer


var button_pressed = null
var first_time = null


func _ready():
	print('main menu ready')
	print("button pressed : ", button_pressed)
	fade_timer.start()
	main_buttons_container.visible = true
	play_buttons_container.visible = false
	fade_control.visible = true
	fade_control.get_node("AnimationPlayer").play("fade_out")
	first_time = GameVariables.best_score == 0 && GameVariables.best_score_spelless == 0;


func _on_classic_mode_button_pressed():
	GameVariables.gamemode = "classic"
	button_pressed = "play"
	play_fade_animation()


func _on_spelless_mode_button_pressed():
	GameVariables.gamemode = "spelless"
	button_pressed = "play"
	play_fade_animation()



func _on_adventure_mode_button_pressed():
	GameVariables.gamemode = "adventure"
	button_pressed = "play-adventure"
	play_fade_animation()


func _on_play_button_pressed():
	main_buttons_container.visible = false
	play_buttons_container.visible = true


func _on_back_mode_button_pressed():
	main_buttons_container.visible = true
	play_buttons_container.visible = false


func _on_settings_button_pressed():
	button_pressed = "settings"
	play_fade_animation()


func _on_leaderboard_button_pressed():
	leaderboard_ui.show()


func _on_help_button_pressed():
	button_pressed = "help"
	play_fade_animation()


func _on_quit_button_pressed():
	button_pressed = "quit"
	play_fade_animation()


func _on_credits_button_pressed():
	button_pressed = "credits"
	play_fade_animation()


func play_fade_animation():
	fade_control.show()
	fade_timer.start()
	fade_control.get_node("AnimationPlayer").play("fade_in")


func _on_fade_timer_timeout():
	fade_timer.stop()
	print('fade timer timeout')
	if button_pressed == "play":
		var scene_path = "res://scenes/gamemode/free/game.tscn"
		GameVariables.previous_scene = scene_path
		if first_time:
			get_tree().change_scene_to_file("res://scenes/ui/help/game_help_screen.tscn")
		else:
			get_tree().change_scene_to_file(scene_path)
	elif button_pressed == "play-adventure":
		var scene_path = "res://scenes/gamemode/adventure/game_adventure.tscn"
		GameVariables.previous_scene = scene_path
		if first_time:
			get_tree().change_scene_to_file("res://scenes/ui/help/game_help_screen.tscn")
		else:
			get_tree().change_scene_to_file(scene_path)
	elif button_pressed == "help":
		GameVariables.previous_scene = "res://scenes/main_menu_screen.tscn"
		get_tree().change_scene_to_file("res://scenes/ui/help/game_help_screen.tscn")
	elif button_pressed == "settings":
		GameVariables.previous_scene = "res://scenes/main_menu_screen.tscn"
		get_tree().change_scene_to_file("res://scenes/ui/settings/game_settings_screen.tscn")
	elif button_pressed == "credits":
		GameVariables.previous_scene = "res://scenes/main_menu_screen.tscn"
		get_tree().change_scene_to_file("res://scenes/ui/credits/game_credits_screen.tscn")
	elif button_pressed == "quit":
		await Analytics.handle_exit()
		get_tree().quit()
	else:
		print('fade control visible false')
		fade_control.visible = false


func _on_close_button_pressed():
	leaderboard_ui.hide()

