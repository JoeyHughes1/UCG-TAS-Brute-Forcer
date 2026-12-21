extends GameScene
class_name Menu

@export var music : Master.Music
@export var button_group : Control
@export var open_unlock_presents : bool = false

func _enter_tree() -> void:
	if open_unlock_presents:
		Master.current.open_presents()

func _ready():
	play_music.emit(music)
	if button_group != null:
		for i in button_group.get_children():
			if i is not Button:
				continue
			if i.does_overlay:
				i.pressed.connect(overlay.emit.bind(i.GO_TO))
			else:
				i.pressed.connect(switch.emit.bind(i.GO_TO))
