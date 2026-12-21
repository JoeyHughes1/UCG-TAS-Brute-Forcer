extends CreditsPerson

func _on_ouch_detector_body_entered(body: Node2D) -> void:
	$AnimationPlayer.play("bobmunculua")
