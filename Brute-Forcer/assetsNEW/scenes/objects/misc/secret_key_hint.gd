extends AnimatedSprite2D

@export var key_id : StringName

func _ready():
	if Master.save_data.QUEST_PROGRESS < 2 or Master.save_data.quest_keys[key_id]:
		queue_free()
