extends Sprite3D


@export var rotation_frames: Array[int] = []
@export var flipped_frames: Array[bool] = []


func _process(delta: float) -> void:
	var camera = get_viewport().get_camera_3d()
	var angle = (camera.global_position - global_position).signed_angle_to(Vector3.BACK, Vector3.UP)
	angle = fposmod(angle, TAU)
	var idx = int(angle * float(rotation_frames.size()) / TAU)
	frame = rotation_frames[idx]
	flip_h = flipped_frames[idx]
