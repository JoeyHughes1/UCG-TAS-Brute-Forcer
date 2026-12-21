extends Area2D
class_name CoasterStarter

@export var anim : AnimationPlayer
@export var curve_anim : AnimationPlayer
@export var spawn_sequence: SpawnSequence
@export var coaster_bg: ChuckleHillsZone
@export var coins_to_exit: int = 0

var coins_gotten: int = 0
var started: bool = false

var music: AudioStreamPlayer
@export var music_volume: float:
	set(value): if music: music.volume_linear = value
	get(): return music.volume_linear
@export var music_pitch: float:
	set(value): if music: music.pitch_scale = value
	get(): return music.pitch_scale
@export var persistent_pitch: float = 1.0
@onready var coaster_sound: AudioStreamPlayer = $"../CoasterSound"


func _ready() -> void:
	#if PThru.current:
		#music = PThru.current.master.current_song
	if owner is Level:
		if owner.mod_data.mods["hard_mode"]:
			coins_to_exit *= 2

func _exit_tree() -> void:
	#music_volume = 1.0
	#music_pitch = 1.0
	#Engine.time_scale = 1.0
	pass

func _process(delta: float) -> void:
	#if music:
		#music_pitch = persistent_pitch
	#
	#if (coaster_bg.leaving_chuckle_park or coaster_bg._path_follow.progress >= coaster_bg.exit_threshold) and coaster_bg._path_follow.progress < coaster_bg.end_threshold and Input.is_action_pressed(&"RightClick"):
		#$CanvasLayer/Skipping.show()
		#Engine.time_scale = 4.0
		#if music:
			#music_pitch = persistent_pitch * 2.0
	#else:
		#$CanvasLayer/Skipping.hide()
		#Engine.time_scale = 1.0
	pass

func _on_body_entered(body: Node2D) -> void:
	if started:
		return
	if body is Player:
		started = true
		anim.play(&"CoasterStart")
		curve_anim.play(&"coaster_curves")
		spawn_sequence.start_sequence()
		#coaster_sound.play(0.0)
		#var tween = create_tween()
		#tween.tween_property(coaster_sound, "volume_db", -6, 0.6)
		#tween.tween_property(coaster_sound, "pitch_scale", 1.1, 3.0)


func _on_coin_collected() -> void:
	if coins_gotten >= coins_to_exit:
		return
	coins_gotten += 1
	if coins_gotten >= coins_to_exit:
		spawn_sequence.queue_free()
		coaster_bg.leaving_chuckle_park = true
		anim.play(&"CoasterLeave")
		#anim.play(&"CoasterEnd")


func _notification(what: int) -> void:
	#if what == NOTIFICATION_PAUSED:
		#Engine.time_scale = 1.0
	pass
