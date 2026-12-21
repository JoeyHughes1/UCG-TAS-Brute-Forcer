class_name BBCameraPivot
extends Node3D


@export var target: Node3D
@export var path: Path3D
@export var follow_speed: float = 4.0


func _process(delta: float) -> void:
	if target:
		var path_local = path.to_local(target.global_position)
		var offset = path.curve.get_closest_offset(path_local)
		var new_pos = path.to_global(path.curve.sample_baked(offset))
		
		global_position = global_position.lerp(new_pos, follow_speed * delta)
