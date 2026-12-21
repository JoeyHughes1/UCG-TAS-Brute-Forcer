@tool
class_name BBPopBumper
extends Node3D


signal popped()


@export var score: int = 0
@export var pop_force: float
@export var top_graphic: Texture2D:
	set(value):
		top_graphic_material.albedo_texture = value
		top_graphic_material.albedo_color = Color.WHITE if value else Color.TRANSPARENT
	get():
		return top_graphic_material.albedo_texture
@export var ring_graphic: Texture2D:
	set(value):
		ring_graphic_material.albedo_texture = value
		ring_graphic_material.albedo_color = Color.WHITE if value else Color.TRANSPARENT
	get():
		return ring_graphic_material.albedo_texture
@export var cap_color := Color.WHITE:
	set(value): cap_material.albedo_color = value
	get(): return cap_material.albedo_color
@export var base_color := Color.WHITE:
	set(value): base_material.albedo_color = value
	get(): return base_material.albedo_color
@export var pop_sound: AudioStream:
	set(value):
		if not is_inside_tree(): await tree_entered
		pop_sound_player.stream = value
	get(): return pop_sound_player.stream

@export_group("Internal References")
@export var pop_source: Node3D
@export var pop_sound_player: AudioStreamPlayer
@export var cap_material: StandardMaterial3D
@export var base_material: StandardMaterial3D
@export var top_graphic_material: StandardMaterial3D
@export var ring_graphic_material: StandardMaterial3D


func _on_ball_detector_body_entered(body: Node3D) -> void:
	if body is BBPinball:
		if score > 0:
			BBPinballMachine.current.add_score(score, global_position, Color.WHITE)
		
		body.apply_central_impulse(
			pop_source.global_position.direction_to(body.global_position) * pop_force
		)
		pop_sound_player.play()
		popped.emit()
