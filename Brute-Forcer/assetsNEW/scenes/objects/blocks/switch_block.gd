extends Block
class_name SwitchBlock

@export var keep_face := false

func _ready():
	if get_parent() is Level and level == null:
		level = get_parent()
	level.switched.connect(change_face)

func hit(body : CharacterBody2D):
	if body is Player or body is Dog:
		if level.switch_tiles.size() > 0:
			level.switchState = (level.switchState + 1) % level.switch_tiles.size()
			level.switch()
			hit_sound.pitch_scale = randf_range(0.8, 1.2)
			hit_sound.play()
		else:
			hit_sound.pitch_scale = randf_range(0.7, 0.8)
			hit_sound.play()

func change_face():
	if !keep_face:
		$Sprite2D.frame = level.switchState
