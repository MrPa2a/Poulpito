extends CanvasLayer

@onready var score_label = %ScoreLabel
@onready var best_score_label = %BestScoreLabel

@onready var control = $Control
@onready var fade_control = $Control/FadeControl
@onready var fade_timer = $Control/FadeControl/FadeTimer

@onready var game_high_score_screen = %GameHighScoreScreen

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _process(delta):
	pass


func _on_restart_button_pressed():
	GameVariables.save_score()
	get_tree().reload_current_scene()


func _on_quit_button_pressed():
	GameVariables.save_score()
	control.show()
	fade_control.show()
	fade_timer.start()
	fade_control.get_node("AnimationPlayer").play("fade_in")


func _on_fade_timer_timeout():
	get_tree().change_scene_to_file("res://scenes/main_menu_screen.tscn")


func _on_visibility_changed():
	if visible:
		# update score labels
		var score = GameVariables.score
		var best_score = GameVariables.best_score
		score_label.text = "Score : " + str(score)
		best_score_label.text = "Best score : " + str(best_score)
		
		# send analytics
		CustomAnalytics.new_played_game()
		
		if best_score == score && visible:
			get_tree().get_nodes_in_group("ui_screens")[2].visible = true
