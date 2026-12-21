extends CustomEvent

@export var hitbox : CollisionPolygon2D
@export var jumpscare : Sprite2D

func _physics_process(delta: float) -> void:
	if jumpscare.modulate.a8 > 0:
		jumpscare.modulate.a8 -= 2

func _on_body_entered(body: Node2D) -> void:
	level.level_bonus += score_value
	if level.mode == Level.MODES.NORMAL and !level.test_mode and !Master.game_data.current_pthru.modifiers.easy_mode:
		jumpscare.modulate.a8 = 254
	if sound_effect != null and level.mode == Level.MODES.NORMAL and !level.test_mode and !Master.game_data.current_pthru.modifiers.easy_mode:
		sound_effect.play()
	hitbox.set_deferred(&"disabled", true)
