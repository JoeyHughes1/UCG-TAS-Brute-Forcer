extends Node2D

func _ready() -> void:
	await get_tree().process_frame
	var level = owner as Level
	if level:
		for light in level.find_children("*", "PointLight2D"):
			var copy = light.duplicate() as PointLight2D
			copy.global_position += Vector2(512.0, 512.0)
			%MaskViewport.add_child(copy)
