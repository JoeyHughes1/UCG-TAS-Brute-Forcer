extends AnimatedSprite2D

func _ready() -> void:
	set_deferred(&"modulate", Color.from_hsv(randf_range(0.0, 1.0), 0.5, 1.0))
