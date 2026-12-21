extends Button
class_name PthruButton

@export var completion : Label
@export var pthru_name : Label
@export var player_name : Label

@export var peak_sparkles : CPUParticles2D
@export var peaked_modulate : Color

var pthru_array_ID : int

func _init() -> void:
	pressed.connect(_on_pressed)

func mark_peaked() -> void:
	self_modulate = peaked_modulate
	create_tween().tween_property(peak_sparkles, ^"emitting", true, randf() * peak_sparkles.lifetime)

func _on_pressed() -> void:
	Master.play_select_sound()
