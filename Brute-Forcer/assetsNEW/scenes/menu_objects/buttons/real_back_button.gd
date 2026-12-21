## This shit real
extends Button
class_name BackButton

@export var parent : Node2D
@export var GO_TO : Master.GameScenes
@export var with_state : int = 0
@export var overlay_back := false
@export var to_overlay := false

func _on_pressed() -> void:
	Master.play_back_sound()
	if overlay_back:
		parent.back.emit()
	elif to_overlay:
		parent.overlay.emit(GO_TO, with_state)
	else:
		parent.switch.emit(GO_TO, with_state)
