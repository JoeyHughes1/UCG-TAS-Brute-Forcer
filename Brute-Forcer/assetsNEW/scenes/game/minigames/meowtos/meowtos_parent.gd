extends Minigame
class_name Meowtos

@export var joystick : Joystick

var lives := 0

enum GameScenes {
	STARTUP = 0,
	TITLE = 1,
	DEATH = 2,
	LEVEL1 = 3
}

func _ready() -> void:
	super()
	switch_scene(GameScenes.STARTUP)
