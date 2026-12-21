extends AnimatableBody2D
class_name BingusFlipper


@export var active: bool = false

@export_range(0.0, 360.0, 0.1, "radians_as_degrees", "or_greater")
var swing_speed: float = 0.0

@export_range(0.0, 360.0, 0.1, "radians_as_degrees")
var swing_angle: float = 0.0

@export_range(0.0, 360.0, 0.1, "radians_as_degrees", "or_greater")
var gravity: float = 0.0

@export var swing_action: StringName = &"PinballLeft"


var drop_speed: float = 0.0


func _physics_process(delta: float) -> void:
	if active and Input.is_action_pressed(swing_action):
		drop_speed = 0.0
		rotation = maxf(rotation - swing_speed * delta, -swing_angle)
	else:
		drop_speed += gravity * delta
		rotation = minf(rotation + drop_speed * delta, 0.0)
