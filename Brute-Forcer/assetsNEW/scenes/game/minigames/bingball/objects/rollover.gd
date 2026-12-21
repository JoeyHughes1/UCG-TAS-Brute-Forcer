@tool
class_name BBRollover
extends Node3D


signal pressed()


@export var length: float = 1.0:
	set(value):
		if scaled_node:
			scaled_node.scale.z = value
	get():
		if scaled_node:
			return scaled_node.scale.z
		else:
			return NAN

@export_group("Internal References")
@export var animations: AnimationPlayer
@export var scaled_node: Node3D


func _on_ball_detector_body_entered(body: Node3D) -> void:
	if body is BBPinball:
		animations.play(&"press")
		pressed.emit()


func _on_ball_detector_body_exited(body: Node3D) -> void:
	if body is BBPinball:
		animations.play(&"unpress")
