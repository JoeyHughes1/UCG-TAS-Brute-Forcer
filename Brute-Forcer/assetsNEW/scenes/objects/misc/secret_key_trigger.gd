extends Area2D
class_name SecretKeyTrigger

@export var key_id : StringName
@export var give_key := false

func _ready():
	if Master.save_data.QUEST_PROGRESS < 2 or Master.save_data.quest_keys[key_id]:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if give_key:
		Master.save_data.quest_keys[key_id] = true
		Master.save_data.write_save()
		Master.current.secret_key_anim.play(&"Anim")
	queue_free()
