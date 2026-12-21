extends State

var stored_velocity : Vector2

func enter(type : int = 0):
	stored_velocity = player.velocity
	player.velocity = Vector2.ZERO
	player.parry_active = 0
	player.parry_timer = player.PARRY_TIME
	player.sprite.self_modulate = Color(1, 1, 5, 1)
	player.z_index = 1
	player.sfxParry.play()
	player.level.HUD.techBonusAnim.play(&"RESET")
	player.level.HUD.techBonusAnim.play(&"TechBonusSlide")

func exit():
	player.velocity = stored_velocity
	player.sprite.self_modulate = Color(1, 1, 1, 1)
	player.z_index = 0

func update():
	player.parry_timer -= 1
	if player.parry_timer <= 0:
		if player.mod_active("telekinesis"):
			player.transition_to("PTelekinetic")
			return
		else:
			player.transition_to("PMoving", 1)
			return
