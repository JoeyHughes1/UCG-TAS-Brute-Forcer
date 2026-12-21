extends MinigameScene

@export var button_group : Node2D

func _ready() -> void:
	for i : Button in button_group.get_children():
		i.pressed.connect(start.bind(i.name.to_int()))

func start(diff : int) -> void:
	parent.score = diff * 10000
	switch.emit(TypingGame.GameScenes.GAME, diff)
