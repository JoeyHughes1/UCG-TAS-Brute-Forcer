extends Node3D


@export var new_angle_interval: float = 1.0
@export var speed: float = 1.0


var _new_target_cooldown := 0.0
var _target_angle: Quaternion


func _physics_process(delta: float) -> void:
	_new_target_cooldown -= delta
	if _new_target_cooldown <= 0.0:
		_new_target_cooldown += new_angle_interval
		_target_angle = Quaternion.from_euler(Vector3(
			randf_range(-PI, PI),
			randf_range(-PI, PI),
			randf_range(-PI, PI),
		))
	
	quaternion = quaternion.slerp(_target_angle, speed * delta)
