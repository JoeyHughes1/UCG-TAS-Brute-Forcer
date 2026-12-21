@tool
class_name BBStandup
extends Node3D


signal pressed()
signal restored()


@export var color := Color.WHITE:
	set(value): button_material.albedo_color = value
	get(): return button_material.albedo_color
@export var pressed_sound: AudioStream:
	set(value):
		if not is_inside_tree(): await tree_entered
		pressed_sound_player.stream = value
	get(): return pressed_sound_player.stream

@export_group("Internal References")
@export var animations: AnimationPlayer
@export var button_material: StandardMaterial3D
@export var pressed_sound_player: AudioStreamPlayer


var is_pressed := false


func restore() -> void:
	if is_pressed:
		is_pressed = false
		animations.play(&"unpress")
		restored.emit()


func _on_ball_detector_body_entered(body: Node3D) -> void:
	if body is BBPinball and not is_pressed:
		is_pressed = true
		animations.play(&"press")
		pressed.emit()
