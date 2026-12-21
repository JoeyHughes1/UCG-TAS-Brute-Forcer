extends Node2D
class_name Metronome


@export_group("Trigger")
@export var TriggerEvery : int = 2
@export var playTriggerSound : AudioStream
@export var triggerSoundVolume : int
@export var triggerSoundPitch : float = 1.0

@export_group("Trigger Flags")
@export var tile : bool
@export var TriggerSwitchBlock : Block
@export var TriggerBaddieSpawner : Spawner
@export var TriggerList : Array[Node]

@export_group("Other")
@export var player : Player
@export var Visual : bool = true

@export_group("Change Background")
@export var particles : GPUParticles2D
@export var changeEvery : int = 2

@export_group("Internal References")
@export var _graphic : Node2D
@export var _label : Label
@export var _beat_sound : AudioStreamPlayer
@export var _trigger_sound : AudioStreamPlayer
@export var _poof : AnimatedSprite2D
@export var _anim : AnimationPlayer


var _song : AudioStreamPlayer = null
var _beats_per_second : float
var _last_beat : int
var _beats_counted : int = 0
var _anim_right := false
var _current_trigger := 0
var _visuals_stopped := false


func _ready() -> void:
	if get_tree().current_scene is Level:
		return
	
	_song = Master.current.current_song
	
	var stream := _song.stream as AudioStreamOggVorbis
	if not stream:
		return
	var bpm := stream.bpm
	_beats_per_second = bpm / 60.0
	_last_beat = _get_current_beat()
	
	if playTriggerSound:
		_trigger_sound.stream = playTriggerSound
		_trigger_sound.volume_db = triggerSoundVolume
		_trigger_sound.pitch_scale = triggerSoundPitch
	
	_graphic.visible = Visual
	_label.visible = Visual


func _physics_process(delta: float) -> void:
	if get_tree().current_scene is Level:
		return
	
	if particles:
		particles.speed_scale = lerp(particles.speed_scale,0.1,0.05)
	
	if _beats_counted > 6:
		_label.modulate.a -= 0.1
	
	var beat := _get_current_beat()
	if beat != _last_beat:
		_last_beat = beat
		_beats_counted += 1
		_on_beat()


func _get_current_beat() -> int:
	var song_position := _song.get_playback_position() + AudioServer.get_time_since_last_mix()
	song_position -= AudioServer.get_output_latency()
	return int(song_position * _beats_per_second)


func _on_beat() -> void:
	if _beats_counted % TriggerEvery == 0:
		_trigger()
	if particles and _beats_counted % changeEvery == 0:
		particles.speed_scale = 1.0
	if Visual:
		if (_beats_counted + 3) % 4 == 0:
			_beat_sound.pitch_scale = 1.2
		else:
			_beat_sound.pitch_scale = 1.0
		_beat_sound.play()
		
		_anim.play(&"r" if _anim_right else &"l")
		_anim_right = not _anim_right;
	
		if _beats_counted > 14:
			print("poofing")
			_poof.visible = true
			_poof.frame = 0
			_poof.play(&"default")
			Visual = false
			_graphic.visible = false


func _trigger() -> void:
	if TriggerBaddieSpawner:
		TriggerBaddieSpawner.spawn_countdown = 0
	if TriggerSwitchBlock:
		TriggerSwitchBlock.hit(player)
	if playTriggerSound:
		_trigger_sound.play()
	
	if not TriggerList.is_empty():
		for node in TriggerList:
			if not node:
				return
			if tile and node is TileMapLayer:
				node.enabled = false
			node.process_mode = Node.PROCESS_MODE_DISABLED
			node.modulate.a = 0.5
		if not TriggerList[_current_trigger]:
			return
		if tile and TriggerList[_current_trigger] is TileMapLayer:
			TriggerList[_current_trigger].enabled = true
		TriggerList[_current_trigger].process_mode = Node.PROCESS_MODE_INHERIT
		TriggerList[_current_trigger].modulate.a = 1.0
		_current_trigger += 1
		_current_trigger = _current_trigger % TriggerList.size()


func _on_poof_animation_finished() -> void:
	if _poof.visible:
		_poof.queue_free()
