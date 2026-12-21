extends GPUParticles2D


func _ready() -> void:
	emitting = true
	$sfx_break.play()

func _on_finished() -> void:
	queue_free()
