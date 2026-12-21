extends NinePatchRect

func _process(delta: float) -> void:
	if $".." is EditorInactive:
		if $"..".modulate != Color.WHITE:
			$"..".variables.set("color",$"..".modulate)
			$"..".modulate = Color.WHITE
		material.set_shader_parameter(&"MidShade", $"..".variables.get("color"))
		material.set_shader_parameter(&"ExtraShade", $"..".variables.get("color"))
		size.x = $"..".variables.get("sizex")
		size.y = $"..".variables.get("sizey")
		position = Vector2(-0.5 * $"..".variables.get("sizex"), -0.5 * $"..".variables.get("sizey"))
