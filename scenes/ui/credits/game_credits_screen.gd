extends CanvasLayer

func _on_close_button_pressed():
	get_tree().change_scene_to_file(GameVariables.previous_scene)


func handle_url_redirection(url):
	OS.shell_open(url)


func _on_email_label_meta_clicked(meta):
	var email_address = str(meta)
	var subject = "About%20Poulpito"  # Optional: URL-encoded subject
	var mailto_url = "mailto:%s?subject=%s" % [email_address, subject]

	handle_url_redirection(mailto_url)


func _on_sea_creatures_label_meta_clicked(meta):
	handle_url_redirection(str(meta))


func _on_underwater_tiles_label_meta_clicked(meta):
	handle_url_redirection(str(meta))


func _on_music_sounds_label_meta_clicked(meta):
	handle_url_redirection(str(meta))


func _on_privacy_label_meta_clicked(meta):
	handle_url_redirection(str(meta))


func _on_cookie_label_meta_clicked(meta):
	handle_url_redirection(str(meta))
