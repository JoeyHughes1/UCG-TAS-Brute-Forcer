extends AnimatedSprite2D

@export var sound : AudioStreamPlayer

func start_run():
	sound.play()
	var runaway = create_tween()
	runaway.tween_property(self, "global_position:x", 672, 10.0)
