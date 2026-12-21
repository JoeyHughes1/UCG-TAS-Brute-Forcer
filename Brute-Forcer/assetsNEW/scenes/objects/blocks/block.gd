@tool
extends StaticBody2D
class_name Block

@export var size := Vector2(32, 32):
	set(value):
		size = value
		if not is_node_ready():
			await ready
		special_graphic.size = size
		special_graphic.position = Vector2(-0.5 * size.x, -0.5 * size.y)
		collision.shape = collision.shape.duplicate()
		collision.shape.size = size
@export var special_graphic : NinePatchRect
@export var collision : CollisionShape2D
@export var hit_sound : AudioStreamPlayer
@export var popup : ScorePopup
@export var death_FX : String

@export var score_value := 0

@export var dblock_score := false
@export var shader : ShaderMaterial

@export var level : Level

@onready var editorTexture = preload("uid://crllo4mmae8mc")

#Brute-forcer-added
var is_hit := false

func _ready():
	if is_in_group("editorLevel"):
		$NinePatchRect.texture = editorTexture
	if get_parent() is Level:
		level = get_parent()
	if level == null and owner is Level:
		level = owner
	if special_graphic != null:
		special_graphic.material = shader

func hit(body : CharacterBody2D):
	if body is Player or body is Dog:
		is_hit = true
		special_graphic.visible = false
		collision.set_deferred(&"disabled", true)
		hit_sound.play()
		if dblock_score:
			level.dblock_multiplier += 1
			popup.scoreText.text = str(score_value * level.dblock_multiplier)
			level.level_bonus += score_value * level.dblock_multiplier
		else:
			popup.scoreText.text = str(score_value)
			level.level_bonus += score_value
		popup.popup()
