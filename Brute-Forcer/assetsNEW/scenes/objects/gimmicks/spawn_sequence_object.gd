class_name SpawnSequenceObject
extends Node


## If slot is set lower than 0, a random slot will be chosen.
@export var slot: int = -1
@export var delay: float = 0.0
@export var object: PackedScene = null
@onready var coin_warning: AudioStreamPlayer = $"../../CoinWarning"
@onready var ghost_warning: AudioStreamPlayer = $"../../GhostWarning"




func spawn(oncoming: Oncoming, ghost_warning: AudioStreamPlayer, coin_warning: AudioStreamPlayer, rng: RandomNumberGenerator) -> void:
	if delay > 0.0:
		#await create_tween().tween_interval(delay).finished
		await create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_interval(delay).finished
	if not is_inside_tree():
		return
	if object:
		var instance = object.instantiate() as Node2D
		if instance:
			#if instance is Ghost:
				#if not Master.game_data.current_pthru.modifiers.mods["easy_mode"]:
					#ghost_warning.play()
			#else:
				#coin_warning.play()
			oncoming.spawn(instance, rng.randi_range(0, oncoming.slot_count - 1) if slot < 0 else slot)
	for child in get_children():
		if child is SpawnSequenceObject:
			await child.spawn(oncoming,ghost_warning,coin_warning, rng)
