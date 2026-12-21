extends AnimatedSprite2D

@export var sound : AudioStreamPlayer

func start_fly():
	sound.play()
	var runaway = create_tween()
	runaway.tween_property(self, "global_position:y", 392, 2.0)

func happy():
	play(&"happy")
