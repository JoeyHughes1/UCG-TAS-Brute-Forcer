@tool
class_name BBSlingshot
extends Node3D


signal bumped()


@export var force: float = 30.0
@export var length: float = 1.0:
	set(value):
		if not is_inside_tree(): await tree_entered
		scale_node.scale.x = value
	get(): return scale_node.scale.x
@export var bump_sound: AudioStream:
	set(value):
		if not is_inside_tree(): await tree_entered
		bump_sound_player.stream = value
	get(): return bump_sound_player.stream

@export_group("Internal References")
@export var scale_node: Node3D
@export var bump_sound_player: AudioStreamPlayer


func _on_ball_detector_body_entered(body: Node3D) -> void:
	if body is BBPinball:
		body.apply_central_impulse(global_basis.z.normalized() * force)
		bump_sound_player.play()
		bumped.emit()
