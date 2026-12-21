extends Minigame
class_name CatArtist

enum GameScenes {
	TITLE = 0,
	PAINT = 1
}

func _ready() -> void:
	super()
	switch_scene(GameScenes.PAINT)

func _physics_process(delta: float) -> void:
	pass
