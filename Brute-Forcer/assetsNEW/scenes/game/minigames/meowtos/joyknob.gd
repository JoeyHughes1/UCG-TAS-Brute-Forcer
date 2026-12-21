extends Sprite2D
class_name Joyknob

@export var parent : Joystick

@export var MAX_LENGTH = 80
@export var DEADZONE = 8

var pressing := false

func _ready() -> void:
	MAX_LENGTH *= parent.scale.x

func _physics_process(delta: float) -> void:
	if pressing:
		if get_global_mouse_position().distance_to(parent.global_position) <= MAX_LENGTH:
			global_position = get_global_mouse_position()
		else:
			var angle : float = parent.global_position.angle_to_point(get_global_mouse_position())
			global_position.x = parent.global_position.x + cos(angle) * MAX_LENGTH
			global_position.y = parent.global_position.y + sin(angle) * MAX_LENGTH
		get_vector()
	else:
		global_position = lerp(global_position, parent.global_position, delta * 50)
		parent.pos_vector = Vector2.ZERO

func get_vector():
	if abs(global_position.x - parent.global_position.x) >= DEADZONE:
		parent.pos_vector.x = (global_position.x - parent.global_position.x) / MAX_LENGTH
	if abs(global_position.y - parent.global_position.y) >= DEADZONE:
		parent.pos_vector.y = (global_position.y - parent.global_position.y) / MAX_LENGTH

func _on_button_button_down() -> void:
	pressing = true

func _on_button_button_up() -> void:
	pressing = false
