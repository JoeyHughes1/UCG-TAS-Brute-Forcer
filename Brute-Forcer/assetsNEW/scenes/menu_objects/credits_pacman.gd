extends CreditsPerson

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.velocity = Vector2.ZERO
		#Speak dialogue
		if shocked == false:
			$Talk.play()
		dialog_triggered.emit(dialog_key, self)

func _on_ouch_detector_body_entered(body: Node2D) -> void:
	if body is Player:
		if !shocked:
			$Hurt.play()
			dialog_triggered.emit(dialog_key + "_O", self)
			_sprite.play(&"Hurt")
			_sprite.frame = 0
			_sprite.frame_progress = 0.0
		else:
			dialog_triggered.emit(dialog_key + "_O", self)

func shock():
	dialog_key = "MENU_CreditsExtraGoopieWasted"
	_sprite.play(&"Shock")
	shocked = true
