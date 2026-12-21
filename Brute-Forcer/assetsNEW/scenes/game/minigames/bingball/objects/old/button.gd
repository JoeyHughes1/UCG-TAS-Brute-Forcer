@tool
extends Node2D


signal pressed()


@export var color: Color:
	set(value):
		color = value
		if not is_node_ready():
			await ready
		cap.modulate = color
@export var reset_time: float

@export_group("Internal References")
@export var cap: Node2D
@export var cap_indent: Marker2D
@export var sound: AudioStreamPlayer


var _time_pressed: float = 0.0


func _physics_process(delta: float) -> void:
	_time_pressed -= delta
	if _time_pressed <= 0.0:
		cap.position = Vector2.ZERO


func _on_ball_detector_body_entered(body: Node2D) -> void:
	if body is BingusBall:
		if _time_pressed <= 0.0:
			_time_pressed = reset_time
			cap.position = cap_indent.position
			sound.play()
			pressed.emit()
