extends State

const STROKES_PER_PX := 1.0 / 3400.0
const MAX_PITCH_MOUSE_SPEED := 128.0
const SOUND_PITCH_MIN := 0.75
const SOUND_PITCH_MAX := 3.0

@export var jumpy_distance: float = 0.0
@export_custom(0, "radians_as_degrees") var dizzy_intensity: float = 0.0

@onready var sound: AudioStreamPlayer = $"../../Sounds/Telekinesis"

var mouse_speed := Vector2.ZERO

var last_pos: Vector2
var distance_traveled: float = 0.0

func enter(type : int = 0):
	get_viewport().warp_mouse(get_viewport().size * 0.5)

func exit():
	get_viewport().warp_mouse(get_viewport().size * 0.5)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	sound.playing = false
	sound.pitch_scale = SOUND_PITCH_MIN

func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func update():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	player.velocity = lerp(player.velocity, (mouse_speed * 25), 0.01)
	
	sound.playing = true
	var new_scale = lerpf(SOUND_PITCH_MIN, SOUND_PITCH_MAX, maxf(mouse_speed.length() / MAX_PITCH_MOUSE_SPEED, 0.0))
	if new_scale > sound.pitch_scale:
		sound.pitch_scale = new_scale
	else:
		sound.pitch_scale = lerpf(sound.pitch_scale, SOUND_PITCH_MIN, get_physics_process_delta_time() * 3.0)
	
	player.tk_strokes += mouse_speed.length() * STROKES_PER_PX
	var HUD = player.level.HUD
	var strokes_str = "%d[font_size=15].%d[/font_size]" % [player.level.strokes, int(player.tk_strokes * 10.0)]
	HUD.strokes.text = "[rainbow freq=" + str(HUD.strokes_modulate) + " sat=" + str(HUD.strokes_modulate) + " val=1.0]" + tr("GAME_Strokes").format({"stroke" : strokes_str})
	
	mouse_speed = Vector2.ZERO
	
	# burst modifier
	if Input.is_action_just_pressed("Click") and player.mod_active("burst"):
		player.velocity = -player.velocity
		player.sfxBurst.play()
	
	# jumpy modifier
	distance_traveled += last_pos.distance_to(player.global_position)
	last_pos = player.global_position
	if player.mod_active("jumpy"):
		$"../../JumpyPos".scale = Vector2.ONE * float(player.level.bounds) / 256.0
		$"../../JumpyPos/JumpyBar".scale.x = 1.0 - (distance_traveled / jumpy_distance)
		if distance_traveled >= jumpy_distance:
			distance_traveled -= jumpy_distance
			player.transition_to("PJump")
			$"../../Sounds/Jump".play()
	
	# dizzy modifier
	if player.mod_active("dizzy"):
		player.velocity = player.velocity.rotated(get_physics_process_delta_time() * dizzy_intensity)
		$"../../Sprite2D".rotation += get_physics_process_delta_time() * dizzy_intensity

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_speed += event.xformed_by(get_viewport().get_final_transform()).relative * Settings.power_sensitivity
