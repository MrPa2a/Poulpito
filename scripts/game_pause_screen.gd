extends CanvasLayer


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
	get_tree().quit()


func _on_restart_button_pressed():
	get_tree().reload_current_scene()
