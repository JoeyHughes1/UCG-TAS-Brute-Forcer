extends Sprite2D
class_name DecoStoplight

@export var light_size : float = 5.0

@onready var light := $PointLight2D as PointLight2D

const LIGHT_COLORS : Array[Color] = [
	Color(1, 0, 0, 1),
	Color(1, 1, 0, 1),
	Color(0, 1, 0, 1)
]

var light_timer := 0

func _ready() -> void:
	light.texture_scale = light_size

func _physics_process(delta: float) -> void:
	light_timer += 1
	if light_timer > 30:
		frame = (frame + 1) % 3
		light.color = LIGHT_COLORS[frame]
		light_timer = 0
