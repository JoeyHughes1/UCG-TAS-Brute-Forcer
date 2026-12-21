@tool
class_name SevenSegmentDisplay
extends Node2D


@export var value: int:
	set(new_value):
		value = new_value
		_update()
@export_range(0, 1, 1, "or_greater") var digits: int = 0:
	set(new_value):
		digits = new_value
		_update()
@export var color := Color.WHITE:
	set(new_value):
		color = new_value
		_update()

@export_group("Internal References")
@export var digit_scene: PackedScene


func _update() -> void:
	if not is_inside_tree(): await tree_entered
	
	if get_child_count() != digits:
		for child in get_children():
			child.queue_free()
		for i in digits:
			var digit = digit_scene.instantiate() as SevenSegmentDigit
			digit.position.x = float(i) * 16.0
			add_child(digit)
	
	for i in digits:
		var digit = get_child(i) as SevenSegmentDigit
		digit.color = color
		var place = digits - i
		digit.digit = value % int(pow(10, place)) / int(pow(10, place - 1))
