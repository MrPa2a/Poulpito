extends CanvasLayer

@onready var high_score_label = %HighScoreLabel
@onready var pseudo_edit = %PseudoEdit

var high_score = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = false
	if GameVariables.player_name != "":
		pseudo_edit.text = GameVariables.player_name


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_publish_button_pressed():
	var player_name = pseudo_edit.text
	if player_name == "":
		pseudo_edit.tooltip_text = "Please enter a name"
		pass
	else:
		GameVariables.player_name = player_name
		GameVariables.save_player()
		
		var best_score = GameVariables.get_current_mode_best_score()
		var leaderboard_id = GameVariables.get_current_mode_leaderboard_id()
		CustomAnalytics.post_new_score(leaderboard_id, best_score)
		
		get_tree().get_nodes_in_group("ui_screens")[2].visible = false


func _on_ignore_button_pressed():
	get_tree().get_nodes_in_group("ui_screens")[2].visible = false


func _on_visibility_changed():
	if visible == true:
		high_score = GameVariables.get_current_mode_best_score()
		high_score_label.text = "Best score : " + str(high_score)
