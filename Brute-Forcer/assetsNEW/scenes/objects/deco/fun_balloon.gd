@tool
extends Node2D


@export var color: Color = Color.WHITE:
	set(value):
		color = value
		if not is_inside_tree():
			await tree_entered
		_balloon.modulate = color

@export var string_length: float:
	set(value):
		string_length = value
		if not is_inside_tree():
			await tree_entered
		_balloon_point.position.y = -string_length

@export var motion_speed: float
@export var motion_distance: float
@export var motion_noise: Noise

@export_group("Internal References")
@export var _balloon_point: Node2D
@export var _string_line: Line2D
@export var _balloon: Node2D


@onready var _noise_offsets: Vector2 = Vector2(randf(), randf()) * 1000.0
@onready var _last_balloon_pos: Vector2 = _balloon.position
var _time: float = 0.0


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		_time += delta
		_balloon.position = Vector2(
			motion_noise.get_noise_2d(_noise_offsets.x, _time * motion_speed),
			motion_noise.get_noise_2d(_noise_offsets.y, _time * motion_speed)
		) * motion_distance
		
		var x_delta := _balloon.position.x - _last_balloon_pos.x
		_balloon.rotation = -1.0 * x_delta
		_last_balloon_pos = _balloon.position
	
	_string_line.set_point_position(1, _string_line.to_local(_balloon.global_position))
