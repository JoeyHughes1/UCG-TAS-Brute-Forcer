extends Node2D
class_name HorseMeter

@export var health_bar : TextureProgressBar
@export var health_tick : TextureRect

var _tween: Tween = null

func set_health(new_health: int) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.set_ease(Tween.EASE_OUT)
	_tween.set_trans(Tween.TRANS_SPRING)
	_tween.tween_property(health_bar, ^"value", new_health, 0.15)

func make_ticks() -> void:
	for i in int(health_bar.max_value) - 1:
		var x = health_bar.size.x * float(i + 1) / health_bar.max_value
		var tick = health_tick.duplicate() as TextureRect
		tick.position.x = x - 1.0
		tick.position.y = 0.0
		health_bar.add_child(tick)
