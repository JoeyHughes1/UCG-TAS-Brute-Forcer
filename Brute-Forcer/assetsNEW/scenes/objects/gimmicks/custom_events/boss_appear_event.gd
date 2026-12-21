extends CustomEvent

@export var appear_anim : AnimationPlayer

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.transition_to("PWinFake")
		body.horsegoal = self
	appear_anim.play("Anim")
	level.level_active = false

func mute():
	level.get_parent().play_music.emit(Master.Music.NONE, 1.0)
