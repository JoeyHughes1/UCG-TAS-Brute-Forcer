extends State

#var first_frame : bool

func enter(type : int = 0):
	player.sprite.scale = Vector2(0.003, 0.003)
	#player.sfxJoin.play()
	#first_frame = true

func exit():
	pass

func update():
	player.sprite.scale += Vector2(0.001, 0.001)
	if player.sprite.scale >= Vector2(0.064, 0.064):
		player.sprite.scale = Vector2(0.064, 0.064)
		if not player.credits_mode:
			player.level.level_active = true
		if not player.credits_mode and player.level.mode == Level.MODES.DEMO:
			player.transition_to("PAttractIdle")
		elif player.mod_active("telekinesis"):
			player.transition_to("PTelekinetic")
		else:
			player.transition_to("PIdle")
		#player.spawned.emit()
		return
	
	#var mouse_pos := get_viewport().get_mouse_position()
	#if Settings.buffer_shot and Input.is_action_just_released("Click") and not first_frame:
		#player.buffered_shot = ((player.click_pos - mouse_pos) * Settings.power_sensitivity)
		#if Settings.invert_shot:
			#player.buffered_shot *= -1.0
		#if not player.mod_active("god"):
			#player.buffered_shot = player.buffered_shot.limit_length(player.MAX_DRAG)
		#player.buffered_shot_frame = Engine.get_physics_frames()
	#first_frame = false
