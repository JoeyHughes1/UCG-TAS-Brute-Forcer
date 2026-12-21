extends Node2D


@export var coaster_starter: CoasterStarter
@export var digit_1: Sprite2D
@export var digit_2: Sprite2D


func _process(delta: float) -> void:
	var coins_left := coaster_starter.coins_to_exit - coaster_starter.coins_gotten
	digit_1.visible = coins_left >= 10
	digit_1.frame = coins_left / 10
	digit_2.frame = coins_left % 10
