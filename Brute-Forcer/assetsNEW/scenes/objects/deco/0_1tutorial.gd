extends Sprite2D

@export var level : Level

func _ready():
	if level.mod_data.mods["telekinesis"]:
		frame = 1
	else:
		frame = 0
