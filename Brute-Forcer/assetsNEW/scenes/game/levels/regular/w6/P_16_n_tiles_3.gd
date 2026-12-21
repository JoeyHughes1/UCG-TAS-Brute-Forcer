extends TileMapLayer

func _physics_process(delta: float) -> void:
	rotation -= 0.1 * delta;
