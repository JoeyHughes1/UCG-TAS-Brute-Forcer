extends State

var input_to_read : AttractInputs
var input_timer := 0

func enter(type : int = 0):
	player.sfxPickUp.play()
	if player.level.strokes < player.level.loaded_demo.inputs.size():
		input_to_read = player.level.loaded_demo.inputs[player.level.strokes]

func exit():
	input_timer = 0
	input_to_read = null

func update():
	player.velocity += player.additional_velocity
	if player.velocity != Vector2.ZERO and player.additional_velocity == Vector2.ZERO:
		player.velocity = lerp(player.velocity, Vector2.ZERO, player.MAX_DRAG * pow(player.FRIC_COEFF / player.velocity.length(), player.FRIC_POW))
	if input_to_read != null:
		if input_timer > input_to_read.wait_time:
			player.velocity = input_to_read.direction.normalized() * input_to_read.power
			player.level.strokes += 1
			var power := player.velocity.length()
			var weight := inverse_lerp(player.LAUNCH_POWER_MIN, player.LAUNCH_POWER_MAX, power)
			player.sfxLaunched.pitch_scale = lerpf(player.LAUNCH_PITCH_MIN, player.LAUNCH_PITCH_MAX, weight)
			player.transition_to("PMoving")
			player.sfxLaunched.play()
			return
		else:
			input_timer += 1
