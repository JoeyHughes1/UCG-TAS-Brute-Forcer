@tool
class_name BBDropTarget
extends Node3D


signal dropped()
signal restored()


@export var score: int = 0
@export var color := Color.WHITE:
	set(value):
		color = value
		if base_material:
			base_material.albedo_color = color
@export var graphic: Texture2D:
	set(value):
		graphic = value
		if graphic_material:
			graphic_material.albedo_texture = graphic
			graphic_material.albedo_color = Color.WHITE
			if not graphic:
				graphic_material.albedo_color = Color.TRANSPARENT
@export var size := Vector2(0.35, 0.35):
	set(value):
		size = value
		if panel_offset:
			panel_offset.scale.x = size.x
			panel_offset.scale.y = size.y
@export var drop_sound: AudioStream:
	set(value):
		if dropped_sound_player:
			dropped_sound_player.stream = value
	get():
		if dropped_sound_player:
			return dropped_sound_player.stream
		else:
			return null

@export_group("Internal References")
@export var animations: AnimationPlayer
@export var panel_offset: Node3D
@export var base_material: StandardMaterial3D
@export var graphic_material: StandardMaterial3D
@export var dropped_sound_player: AudioStreamPlayer
@export var collision_shape: CollisionShape3D


var is_dropped := false


func restore() -> void:
	if is_dropped:
		is_dropped = false
		animations.play(&"popup")


func _on_ball_detector_body_entered(body: Node3D) -> void:
	if not is_dropped and body is BBPinball:
		if score > 0:
			BBPinballMachine.current.add_score(score, global_position, Color.WHITE)
		
		is_dropped = true
		animations.play(&"drop")
		dropped_sound_player.play()
		dropped.emit()
