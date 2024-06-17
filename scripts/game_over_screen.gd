extends CanvasLayer

@onready var score_label = %ScoreLabel
@onready var best_score_label = %BestScoreLabel

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _process(delta):
	# update score labels
	var score = GameVariables.score
	var best_score = GameVariables.best_score
	score_label.text = "Score : " + str(score)
	best_score_label.text = "Best score : " + str(best_score)


func _on_restart_button_pressed():
	GameVariables.save_score()
	get_tree().reload_current_scene()


func _on_quit_button_pressed():
	GameVariables.save_score()
	get_tree().quit()
