extends VideoStreamPlayer
class_name JumblehouseBG

@export var level : Level

@export var bg_colors : Array[Color]

func _ready() -> void:
	change_bg()

func _physics_process(delta: float) -> void:
	change_bg()

func change_bg():
#	frame = level.switchState
	modulate = bg_colors[level.switchState]
