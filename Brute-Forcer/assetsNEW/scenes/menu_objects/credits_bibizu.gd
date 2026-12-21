extends CreditsPerson

func _on_sprite_2d_animation_finished() -> void:
	_sprite.play(&"Dead")

func _on_ouch_detector_body_entered(body: Node2D) -> void:
	if body is Player:
		$Hurt.play()
		$CollisionShape2D.set_deferred("disabled",true)
		$OuchDetector/CollisionShape2D.set_deferred("disabled",true)
		dialog_triggered.emit(dialog_key + "_O", self)
		_sprite.play(&"Hurt")
		_sprite.frame = 0
		_sprite.frame_progress = 0.0
