extends Sprite2D
class_name DecoBubble

@export var start_down : bool

func _ready():
	$AnimationPlayer.play("bob" + str(int(start_down)))
