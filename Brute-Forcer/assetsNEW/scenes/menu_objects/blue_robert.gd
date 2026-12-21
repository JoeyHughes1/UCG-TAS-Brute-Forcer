extends CreditsPerson

var velocity = 0.0

func _ready():
	super()

func _physics_process(delta):
	position.x -= velocity * delta
	if velocity > 0.0:
		velocity += 400 * delta

func _on_ouch_detector_body_entered(body: Node2D) -> void:
		if body is Player:
			dialog_triggered.emit(dialog_key + "_O", self)
			_sprite.play(&"Hurt")
			_sprite.frame = 0
			_sprite.frame_progress = 0.0
			velocity = 200.0
			print("GICKCNCMSAF")
