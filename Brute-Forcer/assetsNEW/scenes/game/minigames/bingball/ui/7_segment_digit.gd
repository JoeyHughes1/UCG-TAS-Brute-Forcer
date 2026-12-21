@tool
class_name SevenSegmentDigit
extends Sprite2D


@export_range(0, 9, 1) var digit: int = 0:
	set(value):
		digit = value
		if not is_inside_tree(): await tree_entered
		_digit_sprite.frame = digit
@export var color := Color.WHITE:
	set(value):
		if not is_inside_tree(): await tree_entered
		_digit_sprite.modulate = value
	get():
		return _digit_sprite.modulate

@export_group("Internal References")
@export var _digit_sprite: Sprite2D
