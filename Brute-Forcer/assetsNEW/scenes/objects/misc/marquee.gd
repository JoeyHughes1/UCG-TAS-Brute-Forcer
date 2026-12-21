extends Node2D
class_name Marquee

@export var is_y := false
@export var scroll_distance : int
@export var scroll_speed : float

func _physics_process(delta: float) -> void:
	if is_y:
		position.y += scroll_speed
		if (scroll_distance < 0 and position.y < scroll_distance) or (scroll_distance > 0 and position.y > scroll_distance):
			position.y = 0
	else:
		position.x += scroll_speed
		if (scroll_distance < 0 and position.x < scroll_distance) or (scroll_distance > 0 and position.x > scroll_distance):
			position.x = 0
