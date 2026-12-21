extends MinigameScene

var inactive = false

func die():
	inactive = true
	%Sprite2D.visible = true
	%AudioStreamPlayer.play()
	%ContinueDelay.start()

#func _input(event: InputEvent) -> void:
	#if %ContinueDelay.get_time_left() == 0.0 && (Input.is_action_just_pressed("Click") or Input.is_action_just_pressed("RightClick")):
		#%Sprite2D.visible = false
		#inactive = false
		#%AudioStreamPlayer.stop()

func _physics_process(delta: float) -> void:
	if %ContinueDelay.get_time_left() == 0.0 && (Input.is_action_just_pressed("Click") or Input.is_action_just_pressed("RightClick")):
		%Sprite2D.visible = false
		inactive = false
		$Game.timer.start()
		%AudioStreamPlayer.stop()
