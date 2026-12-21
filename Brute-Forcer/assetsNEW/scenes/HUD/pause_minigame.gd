extends GameScene
class_name PauseMinigame

@onready var button_group = $CanvasLayer/PauseButtons

func _ready() -> void:
	$sound.play()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	for i in button_group.get_children() as Array[PauseButton]:
		if i.does_overlay:
			i.pressed.connect(overlay.emit.bind(i.GO_TO))
		elif i.does_back:
			i.pressed.connect(back.emit.bind(-200))
		else:
			i.pressed.connect(switch.emit.bind(i.GO_TO))
