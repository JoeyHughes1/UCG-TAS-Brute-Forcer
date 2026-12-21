@tool
class_name BallCounter
extends Control


@export_range(0, 1, 1, "or_greater") var balls: int:
	set(value):
		balls = value
		_update()
@export var ball_icon: Texture2D:
	set(value):
		ball_icon = value
		_update()
@export var icon_size: Vector2:
	set(value):
		icon_size = value
		_update()

@export_group("Internal References")
@export var icons_container: Control


func _update() -> void:
	if not is_inside_tree(): await tree_entered
	
	for child in icons_container.get_children():
		child.queue_free()
	
	icons_container.custom_minimum_size.y = icon_size.y
	for _i in balls:
		var icon = TextureRect.new()
		icon.texture = ball_icon
		icon.custom_minimum_size = icon_size
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		icons_container.add_child(icon)
