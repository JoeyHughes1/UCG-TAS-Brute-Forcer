extends Node2D
class_name GlowstickBillboard

@onready var sprite := $AnimatedSprite2D as AnimatedSprite2D

func _ready():
	var choice = randi_range(1, sprite.sprite_frames.get_animation_names().size())
	match choice:
		2, 3, 4, 29:
			sprite.scale = Vector2(0.2, 0.2)
		9:
			sprite.scale = Vector2(0.441, 0.441)
		10, 12, 23, 28, 43:
			sprite.scale = Vector2(0.5, 0.5)
		16:
			sprite.scale = Vector2(0.333, 0.333)
		31:
			sprite.scale = Vector2(0.257, 0.273)
		36:
			sprite.scale = Vector2(1.0, 0.875)
		39, 48:
			sprite.scale = Vector2(0.8, 0.8)
		_:
			sprite.scale = Vector2(1, 1)
	sprite.play(str(choice))
