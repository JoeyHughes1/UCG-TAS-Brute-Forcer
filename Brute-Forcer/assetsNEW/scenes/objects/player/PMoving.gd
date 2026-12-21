extends State

@export var jumpy_distance: float = 0.0
@export_custom(0, "radians_as_degrees") var dizzy_intensity: float = 0.0

#var burst_buffer = 0
#var last_pos: Vector2
#var distance_traveled: float = 0.0
#var first_frame : bool

func enter(type : int = 0):
	if not player.credits_mode and type == 0:
		player.level.coin_multiplier = 0
	#burst_buffer = 0
	#first_frame = true

func exit():
	#player.sweat.visible = false
	pass

func update():
	#if player.additional_velocity != Vector2.ZERO:
		#player.sweat.visible = true
	#else:
		#player.sweat.visible = false
	player.velocity += player.additional_velocity
	if player.velocity.length() <= player.STOP_SPEED and player.additional_velocity == Vector2.ZERO:
		player.velocity = Vector2.ZERO
		if not player.credits_mode and player.level.mode == Level.MODES.DEMO:
			player.transition_to("PAttractIdle")
		else:
			player.transition_to("PIdle")
		return
	
	if player.velocity.length() - player.additional_velocity.length() == 0:
		return
	player.velocity = lerp(player.velocity, Vector2.ZERO, player.MAX_DRAG * pow(player.FRIC_COEFF / player.velocity.length(), player.FRIC_POW))
	
	#var mouse_pos := get_viewport().get_mouse_position()
	#if Settings.buffer_shot and Input.is_action_just_released("Click") and not first_frame:
		#player.buffered_shot = ((player.click_pos - mouse_pos) * Settings.power_sensitivity)
		#if Settings.invert_shot:
			#player.buffered_shot *= -1.0
		#if not player.mod_active("god"):
			#player.buffered_shot = player.buffered_shot.limit_length(player.MAX_DRAG)
		#player.buffered_shot_frame = Engine.get_physics_frames()
	#first_frame = false
	
	#if burst_buffer > 0 and player.mod_active("burst"):
		#if Input.is_action_just_pressed("Click"):
			##player.click_pos = player.get_global_mouse_position()
			#player.sfxGrab.play()
			
		#if Input.is_action_pressed("Click"):
			#player.hit_dir.visible = true
			#player.hit_dir.points[1] = ((player.click_pos - mouse_pos) * Settings.power_sensitivity)
			#if Settings.invert_shot:
				#player.hit_dir.points[1] *= -1.0
			#if not player.mod_active("god"):
				#player.hit_dir.points[1] = player.hit_dir.points[1].limit_length(player.MAX_DRAG)
			#if (player.hit_dir.points[1] - player.hit_dir.points[0]).length() < player.DRAG_CANCEL:
				#player.hit_dir.default_color = Color.from_hsv(0, 1, 0.5, 1)
			#else:
				#var hue = ((player.hit_dir.points[1] - player.hit_dir.points[0]).length() - player.DRAG_CANCEL) / (player.MAX_DRAG - player.DRAG_CANCEL)
				#player.hit_dir.default_color = Color.from_hsv(lerpf(player.HUE_WEAKEST, player.HUE_STRONGEST, hue), 0.68, 1, 0.5)
			
		#if Input.is_action_just_released("Click"):
			#player.hit_dir.visible = false
			#if player.velocity.length() < player.DRAG_CANCEL * player.DRAG_MULTIPLIER:
				#player.velocity = Vector2.ZERO
				#player.sfxGrabCancel.play()
				#return
			#player.velocity = player.DRAG_MULTIPLIER * (player.hit_dir.points[1] - player.hit_dir.points[0])
			#player.level.strokes += 1
			#player.level.coin_multiplier = 0
			#player.sfxBurst.play()
			#return
	
	#if player.global_vars.modifier_burst and burst_buffer > 0:
		#if Input.is_action_just_pressed("Click"):
			#player.click_pos = player.get_global_mouse_position()
			##player.get_node("Sounds").get_node("sfxGrab").play()
			#
		#if Input.is_action_pressed("Click"):
			#player.hit_dir.visible = true
			#player.hit_dir.points[1] = (player.click_pos - player.get_global_mouse_position()).limit_length(player.MAX_DRAG) * Vector2(1 - int(player.level.mirror_level) * 2, 1)
			#if (player.hit_dir.points[1] - player.hit_dir.points[0]).length() < player.DRAG_CANCEL:
				#player.hit_dir.default_color = Color.from_hsv(0, 1, 0.5, 1)
			#else:
				#var hue = ((player.hit_dir.points[1] - player.hit_dir.points[0]).length() - player.DRAG_CANCEL) / (player.MAX_DRAG - player.DRAG_CANCEL)
				#player.hit_dir.default_color = Color.from_hsv(lerpf(player.HUE_WEAKEST, player.HUE_STRONGEST, hue), 0.68, 1, 0.5)
			#
		#if Input.is_action_just_released("Click"):
			#player.hit_dir.visible = false
			#if (player.hit_dir.points[1] - player.hit_dir.points[0]).length() < player.DRAG_CANCEL:
				#player.sfxGrabCancel.play()
				#return
			#player.velocity = player.DRAG_MULTIPLIER * (player.hit_dir.points[1] - player.hit_dir.points[0])
			#player.level.strokes += 1
			#player.sfxBurstLaunched.play()
			##if player.velocity.length() > 500:
				##player.tv_p.emit("Move")
			#return
	#
	#burst_buffer += 1
	
	#distance_traveled += last_pos.distance_to(player.global_position)
	#last_pos = player.global_position
	
	#if player.mod_active("jumpy"):
		#$"../../JumpyPos".scale = Vector2.ONE * float(player.level.bounds) / 256.0
		#$"../../JumpyPos/JumpyBar".scale.x = 1.0 - (distance_traveled / jumpy_distance)
		#if distance_traveled >= jumpy_distance:
			#distance_traveled -= jumpy_distance
			#player.transition_to("PJump")
			#$"../../Sounds/Jump".play()
	#
	## dizzy modifier
	#if player.mod_active("dizzy"):
		#player.velocity = player.velocity.rotated(get_physics_process_delta_time() * dizzy_intensity)
		#$"../../Sprite2D".rotation += get_physics_process_delta_time() * dizzy_intensity
