extends Minigame
class_name TypingGame

enum GameScenes {
	TITLE = 0,
	GAME = 1,
	DEATH = 2
}

func _ready() -> void:
	super()
	switch_scene(GameScenes.TITLE)
