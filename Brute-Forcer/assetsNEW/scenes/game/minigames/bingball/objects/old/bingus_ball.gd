extends RigidBody2D
class_name BingusBall


signal lost()


func kill() -> void:
	%DeathSound.playing = true
	%DeathParticles.emitting = true
	%DeathParticles.reparent(get_parent())
	queue_free()
	lost.emit()
