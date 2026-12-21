@tool
extends Block
class_name KeyDoor
var sizex = 32
var sizey = 32
@onready var lock: Sprite2D = $lock

@export var color : Color = Color(1, 1, 1, 1):
	set(value):
		color = value
		special_graphic.material = shader.duplicate()
		special_graphic.material.set_shader_parameter(&"MidShade", color)
		special_graphic.material.set_shader_parameter(&"ExtraShade", color)

func _ready():
	if is_in_group("editorLevel"):
		if level == null && get_parent() is Level:
			level = get_parent()
	else:
		if level == null && owner is Level:
			level = owner
	if sizex != 32: # editor stuff
		size.x = sizex
	if sizey != 32:
		size.y = sizey
	color = color

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	var yay = false
	if level.player != null:
		for key in level.player.has_keys:
			if key.modulate == color:
				yay = true
	if yay:
		lock.modulate.a = lerp(lock.modulate.a,0.0,0.1)
	else:
		lock.modulate.a = lerp(lock.modulate.a,1.0,0.1)

func hit(body : CharacterBody2D):
	if body is Player:
		for key in body.has_keys:
			if key.modulate == color:
				is_hit = true
				body.has_keys.erase(key)
				special_graphic.visible = false
				collision.set_deferred(&"disabled", true)
				#hit_sound.play()
				if dblock_score:
					level.dblock_multiplier += 1
					popup.scoreText.text = str(score_value * level.dblock_multiplier)
					level.level_bonus += score_value * level.dblock_multiplier
				else:
					popup.scoreText.text = str(score_value)
					level.level_bonus += score_value
				popup.popup()
				break
