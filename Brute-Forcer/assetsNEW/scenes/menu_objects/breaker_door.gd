extends StaticBody2D

@export var door_collision : CollisionShape2D
@export var door_hitbox : CollisionShape2D
@export var door_sound : AudioStreamPlayer
@export var door_sprite : AnimatedSprite2D
@export var lock_sprite : Sprite2D

func open_door():
	if Master.save_data.QUEST_PROGRESS < 4:
		return
	door_collision.set_deferred(&"disabled", true)
	door_hitbox.set_deferred(&"disabled", true)
	door_sound.play()
	lock_sprite.visible = false
	door_sprite.play()
