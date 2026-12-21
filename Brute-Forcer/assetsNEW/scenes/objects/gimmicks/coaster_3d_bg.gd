class_name ChuckleHillsZone
extends Node3D


signal chuckle_park_left()
signal frontier_reached()


@export var leaving_chuckle_park: bool = false:
	set(value):
		leaving_chuckle_park = value
		if leaving_chuckle_park:
			_path_follow.reparent(_exit_path)

@export var travel_speed: float
@export var frontier_show_threshold: float
@export var exit_threshold: float
@export var end_threshold: float

@export_group("Internal References")
@export var _path_follow: PathFollow3D
@export var _camera_parent: Node3D
@export var _exit_path: Path3D
@export var _frontier_decor: Node3D


var end_of_the_line: bool = false


#func _process(delta: float) -> void:
	#_path_follow.progress += travel_speed * delta
	#
	#_frontier_decor.visible = _path_follow.progress >= frontier_show_threshold
	#
	#if leaving_chuckle_park:
		#if _path_follow.progress >= exit_threshold:
			#leaving_chuckle_park = false
			#chuckle_park_left.emit()
	#
	#if not end_of_the_line and _path_follow.progress >= end_threshold:
		#end_of_the_line = true
		#frontier_reached.emit()

func _physics_process(delta: float) -> void:
	_path_follow.progress += travel_speed * delta
	
	_frontier_decor.visible = _path_follow.progress >= frontier_show_threshold
	
	if leaving_chuckle_park:
		if _path_follow.progress >= exit_threshold:
			leaving_chuckle_park = false
			chuckle_park_left.emit()
	
	if not end_of_the_line and _path_follow.progress >= end_threshold:
		end_of_the_line = true
		frontier_reached.emit()
