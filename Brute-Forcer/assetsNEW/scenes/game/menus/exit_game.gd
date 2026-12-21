extends Menu

func _on_earth_animation_finished():
	Master.save_data.write_save()
	ModLoader.quit_cleanly()
	get_tree().quit()
