extends GameScene
class_name Minigame

var score := 0

@export var packed_minigame_scenes : Array[PackedScene] = []

func _ready() -> void:
	play_music.emit(Master.Music.NONE)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Pause"):
		overlay.emit(Master.GameScenes.PAUSE_MINIGAME)

var base_scene : MinigameScene

## Switches from the current base scene to a new base scene.
## Value of "to_scene" depends on special enums for each minigame.
func switch_scene(to_scene : int, with_state : int = 0) -> void:
	if is_instance_valid(base_scene):
		base_scene.queue_free()
	
	base_scene = packed_minigame_scenes[to_scene].instantiate() as MinigameScene
	base_scene.switch.connect(switch_scene)
	base_scene.state = with_state
	base_scene.parent = self
	add_child(base_scene)
