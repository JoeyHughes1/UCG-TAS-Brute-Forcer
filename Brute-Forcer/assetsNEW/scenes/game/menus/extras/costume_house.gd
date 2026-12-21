extends Menu
class_name CostumeHouse

static var pan_position := 0.0

@export var total_objects : int

@onready var song := $Music as AudioStreamPlayer
@onready var camera := $Camera2D as Camera2D
@onready var HUD := $HUD as CanvasLayer
@onready var l_button := %LButton as TextureButton
@onready var r_button := %RButton as TextureButton
@onready var costumes := %Costumes as Node2D

const CAM_SPEED := 5.0

var pan_dir_left := false
var pan_dir_right := false
var costume_button_group := ButtonGroup.new()

var nighttime := false

var stage: int = 0:
	set(value):
		stage = value
		for i in song.stream.stream_count:
			if i <= stage + 1:
				song.stream.set_sync_stream_volume(i, 0.0)
			else:
				song.stream.set_sync_stream_volume(i, -INF)

func _enter_tree() -> void:
	Utils.update_unlocked_skins()

func _ready():
	super()
	Utils.update_copycat()
	for costume: LivingCostume in costumes.get_children():
		costume.button.button_group = costume_button_group
		if costume.costume_id == Master.save_data.current_costume:
			costume.button.button_pressed = true
	camera.position.x = pan_position
	stage = 0
	song.play()
	l_button.button_down.connect(pan_dir.bind(false, true))
	l_button.button_up.connect(pan_dir.bind(false, false))
	r_button.button_down.connect(pan_dir.bind(true, true))
	r_button.button_up.connect(pan_dir.bind(true, false))
	
	await get_tree().process_frame
	var ratio := float(get_tree().get_node_count_in_group(&"costume_house_unlocks")) / float(total_objects)
	stage = int(ratio * float(song.stream.stream_count - 1))
	$Background/NightSky.hide()
	if Time.get_time_dict_from_system(false).get("hour") < 6 ||Time.get_time_dict_from_system(false).get("hour") > 21:
		nighttime = true
		$Graphics/Lights/CanvasModulate.color = Color(0.0,0.10,0.55)
		$Graphics/Lights/Outside/PointLight2D.energy = 0.1
		$Graphics/Lights/Outside/PointLight2D3.energy = 0.1
		$Background/NightSky.show()

func _physics_process(delta: float) -> void:
	#var mouse_pos := get_viewport().get_mouse_position()
	#if mouse_pos.x <= 384.0 and mouse_pos.x >= 256.0 and mouse_pos.y >= 64.0:
		#var weight = inverse_lerp(384.0, 256.0, mouse_pos.x)
		#camera.position.x -= CAM_SPEED * weight
	#elif mouse_pos.x >= 640.0 and mouse_pos.y >= 64.0:
		#var weight = inverse_lerp(640.0, 768.0, mouse_pos.x)
		#camera.position.x += CAM_SPEED * weight
	pan_position += (-int(pan_dir_left) * CAM_SPEED) + (int(pan_dir_right) * CAM_SPEED)
	pan_position = clampf(pan_position, 0.0, 1152.0)
	camera.position.x = pan_position

func _on_back_pressed() -> void:
	switch.emit(Master.GameScenes.EXTRAS_MENU)

func pan_dir(right : bool, state : bool):
	if right:
		pan_dir_right = state
	else:
		pan_dir_left = state
