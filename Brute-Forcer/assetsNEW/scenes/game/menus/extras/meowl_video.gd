extends Menu

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	switch.emit(Master.GameScenes.MINIGAME_PHONE)
