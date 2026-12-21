extends Sprite2D

@export var key_id : StringName
@export var button : TextureButton

@export var click_sound : AudioStreamPlayer

var terry_clicks := 0

var runaway : Tween = null

func _ready():
	if Master.save_data.QUEST_PROGRESS < 2 or Master.save_data.quest_keys[key_id]:
		button.disabled = true

func _on_texture_button_pressed() -> void:
	if terry_clicks < 15:
		terry_clicks += 1
		scale += Vector2(0.02, 0.02)
		click_sound.play()
	else:
		button.disabled = true
		Master.save_data.quest_keys[key_id] = true
		Master.save_data.write_save()
		Master.current.secret_key_anim.play(&"Anim")
		var runaway = create_tween()
		flip_h = true
		runaway.tween_property(self, "global_position:x", 352, 1.0).set_ease(Tween.EASE_IN)
