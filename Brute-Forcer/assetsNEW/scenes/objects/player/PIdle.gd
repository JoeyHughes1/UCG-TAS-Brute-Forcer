extends State

var old_velocity : Vector2

func enter(type : int = 0):
	#player.sfxPickUp.play()
	player.hit_dir.visible = false
	#if Input.is_action_pressed("Click"):
		#player.sfxGrab.play()
	#elif Engine.get_physics_frames() - player.buffered_shot_frame < Player.SHOT_BUFFER_FRAMES:
		#player.buffered_shot_frame = 0
		#old_velocity = player.velocity
		#player.velocity = player.DRAG_MULTIPLIER * player.buffered_shot
		#var power := player.velocity.length()
		#if player.velocity.length() < player.LAUNCH_POWER_MIN:
			#player.velocity = old_velocity
			#player.sfxGrabCancel.play()
			#return
		#if not player.credits_mode:
			#player.level.strokes += 1
		#
		#var weight := inverse_lerp(player.LAUNCH_POWER_MIN, player.LAUNCH_POWER_MAX, power)
		#player.sfxLaunched.pitch_scale = lerpf(player.LAUNCH_PITCH_MIN, player.LAUNCH_PITCH_MAX, weight)
		#player.sfxLaunchedDizzy.pitch_scale = lerpf(player.LAUNCH_PITCH_MIN, player.LAUNCH_PITCH_MAX, weight)
		#
		#player.transition_to("PMoving")
		#if player.mod_active("dizzy"):
			#player.sfxLaunchedDizzy.play()
		#else:
			#player.sfxLaunched.play()
	
	#var tween = create_tween().set_trans(Tween.TRANS_CUBIC)
	#tween.tween_property(player.sprite, ^"self_modulate", Color(1.25, 1.25, 1.25), 0.1)
	#tween.tween_property(player.sprite, ^"self_modulate", Color(1.0, 1.0, 1.0), 0.1)
	

func exit():
	pass

func update():
	#if randi_range(0, 100000) == 0:
		#player.say("GAME_Flavor1")
	player.velocity += player.additional_velocity
	if player.velocity != Vector2.ZERO and player.additional_velocity == Vector2.ZERO:
		player.velocity = lerp(player.velocity, Vector2.ZERO, player.MAX_DRAG * pow(player.FRIC_COEFF / player.velocity.length(), player.FRIC_POW))
	#if Input.is_action_just_pressed("Click"):
		##player.click_pos = player.get_global_mouse_position()
		#player.sfxGrab.play()
		
	#var mouse_pos = get_viewport().get_mouse_position()
	#player.hit_dir.points[1] = ((player.click_pos - mouse_pos) * Settings.power_sensitivity)
	#if Settings.invert_shot:
		#player.hit_dir.points[1] *= -1.0
	#if not player.mod_active("god"):
		#player.hit_dir.points[1] = player.hit_dir.points[1].limit_length(player.MAX_DRAG)
	#if Input.is_action_pressed("Click"):
		###TODO: Fix distance calculations for changed level sizes.
		#player.hit_dir.visible = true
		#if (player.hit_dir.points[1] - player.hit_dir.points[0]).length() < player.DRAG_CANCEL:
			#player.hit_dir.default_color = Color.from_hsv(0, 1, 0.5, 1)
		#else:
			#var hue = ((player.hit_dir.points[1] - player.hit_dir.points[0]).length() - player.DRAG_CANCEL) / (player.MAX_DRAG - player.DRAG_CANCEL)
			#player.hit_dir.default_color = Color.from_hsv(lerpf(player.HUE_WEAKEST, player.HUE_STRONGEST, hue), 0.68, 1, 0.5)
	
	if player.shot_is_queued:
		var shot := player.queued_shot
		player.shot_is_queued = false
		
		var shot_dir := shot.limit_length(player.MAX_DRAG) if not player.mod_active("god") else shot
		var velocity: Vector2 = shot_dir * player.DRAG_MULTIPLIER
		var power = velocity.length()
		if power < player.LAUNCH_POWER_MIN:
			player._shot_success.emit(false)
			return
		
		player.velocity = velocity
		if not player.credits_mode:
			player.level.strokes += 1
		
		player._shot_success.emit(true)
		player.transition_to("PMoving")
		
		
	#if Input.is_action_just_released("Click"):
		#player.hit_dir.visible = false
		#old_velocity = player.velocity
		#player.velocity = player.DRAG_MULTIPLIER * (player.hit_dir.points[1] - player.hit_dir.points[0])
		#var power := player.velocity.length()
		#if player.velocity.length() < player.LAUNCH_POWER_MIN:
			#player.velocity = old_velocity
			#player.sfxGrabCancel.play()
			#return
		#if not player.credits_mode:
			#player.level.strokes += 1
		#
		#var weight := inverse_lerp(player.LAUNCH_POWER_MIN, player.LAUNCH_POWER_MAX, power)
		#player.sfxLaunched.pitch_scale = lerpf(player.LAUNCH_PITCH_MIN, player.LAUNCH_PITCH_MAX, weight)
		#player.sfxLaunchedDizzy.pitch_scale = lerpf(player.LAUNCH_PITCH_MIN, player.LAUNCH_PITCH_MAX, weight)
		#
		#player.transition_to("PMoving")
		#if player.mod_active("dizzy"):
			#player.sfxLaunchedDizzy.play()
		#else:
			#player.sfxLaunched.play()
		#return
