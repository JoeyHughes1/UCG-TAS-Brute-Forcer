extends State

var anim_timer := 0

func enter(type : int = 0):
	anim_timer = 0
	player.hit_dir.visible = false
	player.collision_layer = 0
	player.collision_mask = player.jump_collision_mask
	#player.hitbox.set_deferred(&"disabled", true)
	player.z_index = 1

func exit():
	player.z_index = 0
	player.jump_death_buffer = 5
	player.collision_layer = 2
	player.collision_mask = player.normal_collision_mask
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func update():
	if player.mod_active("telekinesis"):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	anim_timer += 1
	if anim_timer > player.JUMP_TIME:
		player.sprite.scale = Vector2(0.064, 0.064)
		player.hitbox.set_deferred(&"disabled", false)
		if player.mod_active("telekinesis"):
			player.transition_to("PTelekinetic")
			return
		else:
			player.transition_to("PMoving", 1)
			return
	elif anim_timer > player.JUMP_TIME / 2:
		player.sprite.scale = lerp(player.sprite.scale, Vector2(0.15, 0.15), -0.13)
	else:
		player.sprite.scale = lerp(player.sprite.scale, Vector2(0.15, 0.15), 0.13)
