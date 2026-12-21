extends Node

@export var level : Level
@export var objects_to_remove : Array[Node2D]
@export var objects_to_add : Array[Node2D]

func _ready() -> void:
	if level.mode == Level.MODES.NORMAL and !level.test_mode and level.mod_data.mods["easy_mode"]:
		for i in objects_to_remove:
			i.queue_free()
		for i in objects_to_add:
			i.visible = true
		level.get_parent().play_music.emit(Master.Music.NONE, 1.0)
	else:
		for i in objects_to_add:
			i.queue_free()
