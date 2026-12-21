extends Minigame
class_name BartBash

enum GameScenes {
	GAME = 0
}

func _ready() -> void:
	super()
	switch_scene(GameScenes.GAME)
