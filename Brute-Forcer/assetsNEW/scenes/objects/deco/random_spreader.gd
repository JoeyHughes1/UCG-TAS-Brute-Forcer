@tool
class_name RandomSpreader
extends Node2D

@export var amount: int = 1
@export var zone: Rect2:
	set(value):
		zone = value
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	for child in get_children():
		if child is Node2D:
			remove_child(child)
			for _i in amount:
				var copy = child.duplicate()
				copy.position = Vector2(
					randf_range(zone.position.x, zone.end.x),
					randf_range(zone.position.y, zone.end.y)
				)
				add_child(copy)
			child.queue_free()


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(zone, Color.PURPLE, false, 4.0)
