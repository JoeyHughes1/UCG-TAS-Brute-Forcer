class_name BingballGameplay
extends MinigameScene


@export var machine_scenes: Dictionary[BingballGame.PinballMachine, PackedScene]

@export_group("Internal References")
@export var _viewport: SubViewport


func _ready() -> void:
	var instance = machine_scenes[state].instantiate()
	_viewport.add_child(instance)
