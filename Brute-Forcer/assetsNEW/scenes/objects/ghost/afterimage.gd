extends Sprite2D
class_name Afterimage
var shaky := false
var xshak := 0.0
var yshak := 0.0
func _ready() -> void:
	if shaky:
		xshak = randf_range(-10,10) #mmm... magic numbers...
		yshak = randf_range(-10,10)
		scale *= randf_range(0.8,1.1)

func _physics_process(delta: float) -> void:
	modulate.a -= 0.05
	if shaky:
		offset.x += xshak
		offset.y += yshak
	if modulate.a <= 0:
		queue_free()
