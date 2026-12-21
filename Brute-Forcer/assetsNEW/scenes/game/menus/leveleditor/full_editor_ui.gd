extends GameScene
class_name EditorUI
var test_mode := false
@onready var ed: levelEditor = $levelEditor

func _ready() -> void:
	play_music.emit(Master.Music.NONE)

func _physics_process(delta: float) -> void:
	if !test_mode and Input.is_action_just_pressed("Pause") and ed.selectedThing == null:
		overlay.emit(Master.GameScenes.CONFIRM, 2)
