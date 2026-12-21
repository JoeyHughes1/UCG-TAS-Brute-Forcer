extends PointLight2D
var time := 0
func _process(delta: float) -> void:
	time += 2
	if time > 10:
		color.a -= randf_range(0,1)
		time = randf_range(-60,5)
	color.a = lerp(color.a,1.0,0.1)
