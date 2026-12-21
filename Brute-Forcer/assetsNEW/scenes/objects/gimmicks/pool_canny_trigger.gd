extends Area2D

@export var animation_player: AnimationPlayer

var triggered := false

func _on_body_entered(body: Node2D) -> void:
	if not Master.game_data.current_pthru:
		return
	if not triggered and body is Player and Master.game_data.current_pthru.can_swim:
		triggered = true
		animation_player.play(&"show")
		if Master.save_data.QUEST_PROGRESS <= 0:
			Master.save_data.QUEST_PROGRESS = 1
			Master.save_data.write_save()
