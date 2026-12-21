extends CanvasLayer
class_name NukeExplosions

func _ready():
	if get_children().size() != 0:
		get_child(-1).animation_finished.connect(explosion_done)
	for explosion : AnimatedSprite2D in get_children():
		explosion.visible = true
		explosion.global_position = Vector2(randf_range(explosion.global_position.x - 96, explosion.global_position.x + 96), randf_range(explosion.global_position.y - 96, explosion.global_position.y + 96))
		explosion.play()
		await get_tree().create_timer(3.0 / 60.0).timeout

func explosion_done():
	queue_free()
