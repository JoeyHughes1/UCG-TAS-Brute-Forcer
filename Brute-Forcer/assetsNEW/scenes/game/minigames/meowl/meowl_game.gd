extends Minigame
class_name MeowlGame

@onready var hud_bg := $HUD/BG as Sprite2D
var color_change := 0.0

enum GameScenes {
	TITLE = 0,
	GAME = 1,
	DEATH = 2
}

func _ready() -> void:
	super()
	switch_scene(GameScenes.GAME)

func _physics_process(delta: float) -> void:
	super(delta)
	color_change = fmod(color_change + 1/360.0, 1.0)
	hud_bg.modulate.h = color_change
