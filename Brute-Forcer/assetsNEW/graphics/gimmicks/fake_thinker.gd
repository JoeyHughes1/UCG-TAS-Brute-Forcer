extends Sprite2D
class_name FakeThinker

@export var level : Level
@export var final_ghost : FinalGhost

func _ready():
	texture = Master.costume.graphic
	material = Master.costume.material

func _physics_process(delta: float) -> void:
	if final_ghost and final_ghost.active:
		var pos := final_ghost.position
		pos += Vector2(level.bounds, level.bounds)
		pos *= level.camera.zoom
		pos.x += 256
		position = pos
