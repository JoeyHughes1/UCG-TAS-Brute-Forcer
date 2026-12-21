@tool
extends Node2D


@export var closed_length: float:
	set(value):
		closed_length = value
		length = closed_length

@export var open_time: float
@export var close_time: float

@export_group("Internal References")
@export var sprite: Sprite2D
@export var collision_shape: CollisionShape2D


var length: float:
	set(value):
		length = value
		if not is_node_ready():
			await ready
		sprite.region_rect.size.x = length
		sprite.offset.x = length * 0.5
		collision_shape.shape.size.x = length
		collision_shape.position.x = length * 0.5

var tween: Tween = null


func open() -> void:
	if tween:
		tween.kill()
	tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, ^"length", 0.0, open_time)

func close() -> void:
	tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, ^"length", closed_length, close_time)
