extends Area2D
var color := Color.WHITE
var energy := 1
func _ready() -> void:
	if !is_in_group("editorObject"):
		$Sprite2D.hide()
