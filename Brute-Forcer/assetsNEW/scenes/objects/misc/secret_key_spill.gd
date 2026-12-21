extends Area2D

var spill_cleans := 0

@export var key_id : StringName
@export var level : Level
@export var marcy_anim : AnimationPlayer
@export var clean_sound : AudioStreamPlayer

func _on_body_entered(body: Node2D) -> void:
	if spill_cleans < 10:
		spill_cleans += 1
		scale -= Vector2(0.085, 0.085)
		clean_sound.play()
	else:
		$CollisionShape2D.set_deferred(&"disabled", true)
		marcy_anim.play(&"Deactivate")

func give_key():
	Master.save_data.quest_keys[key_id] = true
	Master.save_data.write_save()
	Master.current.secret_key_anim.play(&"Anim")

func do_music():
	level.get_parent().play_music.emit(Master.Music.SECRET_MARCY, 1.0)

func do_anim():
	marcy_anim.play(&"Activate")
