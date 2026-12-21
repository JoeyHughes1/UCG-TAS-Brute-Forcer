extends Node2D


@export var from_hz: float
@export var to_hz: float

@export var jump_scale: float
@export var gravity: float

@export_group("Bus Setup")
@export var bus: StringName
@export var effect_index: int = 0


var fall_speed: float = 0.0
var last_magnitude: float = 0.0

@onready var spectrum: AudioEffectSpectrumAnalyzerInstance = \
	AudioServer.get_bus_effect_instance(AudioServer.get_bus_index(bus), 0)


func _physics_process(delta: float) -> void:
	var left_right = spectrum.get_magnitude_for_frequency_range(
		from_hz, to_hz,
		AudioEffectSpectrumAnalyzerInstance.MAGNITUDE_MAX
	)
	var magnitude = (left_right.x + left_right.y) * 0.5
	
	if magnitude > last_magnitude:
		last_magnitude = magnitude
		fall_speed = 0.0
	else:
		fall_speed += gravity * delta
		last_magnitude -= fall_speed * delta
	
	$Sprite2D.position.y = -jump_scale * last_magnitude * 0.5
