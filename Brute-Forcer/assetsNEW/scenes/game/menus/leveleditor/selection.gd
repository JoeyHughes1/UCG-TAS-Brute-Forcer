extends ReferenceRect
@onready var editor: levelEditor = $".."

func _process(delta: float) -> void:
	if editor.selectedThing != null:
		$name.text = editor.selectedThing.name
	#$topLeftCorner.position = Vector2(-4,-4)
	##$topRightCorner.position = Vector2(size.x + 4,-4)
	##$bottomLeftCorner.position = Vector2(-4,size.y+4)
	#$bottomRightCorner.position = Vector2(size.x + 4,size.y+4)
	#if get_global_mouse_position().distance_to($bottomRightCorner.global_position + $bottomRightCorner.offset) < 8:
		#$bottomRightCorner.scale = Vector2.ONE * 1.2
		#editor.cursorOverSel = true
	#else:
		#$bottomRightCorner.scale = Vector2.ONE
		#editor.cursorOverSel = false


#func _input(event):
	#if event is InputEventMouseMotion:
		#if Input.is_action_pressed("Click"):
			#if get_global_mouse_position().distance_to($bottomRightCorner.global_position + $bottomRightCorner.offset) < 8:
				#$bottomRightCorner.offset = get_global_mouse_position() - $bottomRightCorner.global_position
				#editor.selectedThing.scale = Rect2($topLeftCorner.global_position.x,$topLeftCorner.global_position.y,$bottomRightCorner.global_position.x + $bottomRightCorner.offset.x - $topLeftCorner.global_position.x,$bottomRightCorner.global_position.y + $bottomRightCorner.offset.y - $topLeftCorner.global_position.y ).size / editor.getObjRect(editor.selectedThing)	
				##editor.selectedThing.position += Rect2($topLeftCorner.global_position.x,$topLeftCorner.global_position.y,$bottomRightCorner.global_position.x + $bottomRightCorner.offset.x - $topLeftCorner.global_position.x,$bottomRightCorner.global_position.y + $bottomRightCorner.offset.y - $topLeftCorner.global_position.y ).size / editor.getObjRect(editor.selectedThing)/2
				#$bottomRightCorner.offset = Vector2.ZERO
