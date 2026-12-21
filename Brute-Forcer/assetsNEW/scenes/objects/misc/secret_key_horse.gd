extends Node2D
@export var key_id : StringName


func _ready():
	if Master.save_data.QUEST_PROGRESS < 2 or Master.save_data.quest_keys[key_id]:
		queue_free()


func _on_horse_boss_died_for_good() -> void:
	$horsed.start()


func awardKey():
	Master.save_data.quest_keys[key_id] = true
	Master.save_data.write_save()
	Master.current.secret_key_anim.play(&"Anim")
	queue_free()


func _on_horsed_timeout() -> void:
	$AnimationPlayer.play("appear")
