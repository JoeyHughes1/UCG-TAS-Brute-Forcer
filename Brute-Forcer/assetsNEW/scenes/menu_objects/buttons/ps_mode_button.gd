extends FakeButton
class_name PSModeButton

@export var sprite : Sprite2D

func _physics_process(delta):
	if Input.is_action_just_pressed("Click"):
		if mouse_on:
			#parent.parent.emit(manager, ID)
			parent.select_mode = !parent.select_mode
			sprite.frame = int(parent.select_mode)
