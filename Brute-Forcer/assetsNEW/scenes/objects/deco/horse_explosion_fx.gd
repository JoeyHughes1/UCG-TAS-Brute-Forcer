extends AnimatedSprite2D
class_name HorseExplosion
@onready var sfx: AudioStreamPlayer = $AudioStreamPlayer
var quiet := false

func _ready() -> void:
	if quiet:
		scale = Vector2(0.5,0.5)
		sfx.volume_db = -5
	sfx.pitch_scale = randf_range(0.9,1.1)

func _on_animation_finished() -> void:
	queue_free()
