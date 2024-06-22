extends CanvasLayer

@onready var fade_control = $Container/FadeControl
@onready var fade_timer = $Container/FadeControl/FadeTimer
@onready var leaderboard_ui = %LeaderboardUI

var button_pressed = null

func _ready():
	print('main menu ready')
	print("button pressed : ", button_pressed)
	fade_timer.start()
	fade_control.visible = true
	fade_control.get_node("AnimationPlayer").play("fade_out")

func _on_play_button_pressed():
	button_pressed = "play"
	play_fade_animation()

func _on_settings_button_pressed():
	button_pressed = "settings"


func _on_help_button_pressed():
	button_pressed = "help"


func _on_quit_button_pressed():
	button_pressed = "quit"
	play_fade_animation()


func play_fade_animation():
	fade_control.show()
	fade_timer.start()
	fade_control.get_node("AnimationPlayer").play("fade_in")


func _on_fade_timer_timeout():
	fade_timer.stop()
	print('fade timer timeout')
	if button_pressed == "play":
		get_tree().change_scene_to_file("res://scenes/game.tscn")
	elif button_pressed == "quit":
		await Analytics.handle_exit()
		get_tree().quit()
	else:
		print('fade control visible false')
		fade_control.visible = false


func _on_leaderboard_button_pressed():
	leaderboard_ui.show()


func _on_close_button_pressed():
	leaderboard_ui.hide()
