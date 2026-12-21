extends MinigameScene

func _physics_process(delta: float) -> void:
	if $static.playing:
		$static.pitch_scale += 0.005

func _on_static_finished() -> void:
	$CanvasLayer.visible = false
	$AnimationPlayer.play(&"startup")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	switch.emit(Meowtos.GameScenes.TITLE)
