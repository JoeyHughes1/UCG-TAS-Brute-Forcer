class_name SpawnSequence
extends Node


const RNG_WINDOW_SIZE := 6


@export var loop_start: int = 0
@export var oncoming: Oncoming
@onready var coin_warning: AudioStreamPlayer = $"../CoinWarning"
@onready var ghost_warning: AudioStreamPlayer = $"../GhostWarning"


var _start_frame : int
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_start_frame = Engine.get_physics_frames()


func start_sequence() -> void:
	## Brute-forcer-added
	if Main.chuckle_coaster_rng_seed == 0:
		var frames_from_start := (Engine.get_physics_frames() - _start_frame)
		_rng.seed = hash(frames_from_start / RNG_WINDOW_SIZE)
	else: 
		_rng.seed = hash(Main.chuckle_coaster_rng_seed)
	var i := 0
	while(is_inside_tree()):
		var next_spawn := get_child(i) as SpawnSequenceObject
		if next_spawn:
			await next_spawn.spawn(oncoming,ghost_warning,coin_warning,_rng)
		i += 1
		if i >= get_child_count():
			i = loop_start
