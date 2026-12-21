extends Minigame
class_name UncannyDash

enum GameScenes {
	GAME = 0,
}

func _ready() -> void:
	super()
	switch_scene(GameScenes.GAME)
