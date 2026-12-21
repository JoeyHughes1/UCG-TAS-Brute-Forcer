extends Node

func _process(delta: float) -> void:
	if $".." == EditorInactive:
		$"..".variables.set("color",$"..".modulate)
