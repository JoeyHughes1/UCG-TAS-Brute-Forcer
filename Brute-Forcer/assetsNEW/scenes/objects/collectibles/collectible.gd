extends Area2D
class_name Collectible

signal collected()

@export var collect_sound : AudioStreamPlayer
@export var graphic : AnimatedSprite2D
@export var collision : CollisionShape2D
@export var popup : ScorePopup
@export var death_FX : String
@export var do_thought : String
@export var light : PointLight2D
@export var show_light : bool = false

@export var score_value := 0
@export var coin_multiply : bool = false
@export var coin_multiply_value := 0

@export var does_speed := false
@export var set_speed := 0.0

@export var level : Level

var is_collected := false

func _ready():
	if level == null and owner is Level:
		level = owner
	if get_parent() is Level:
		level = get_parent()
	graphic.modulate = level.level_shade
	if light != null:
		light.visible = show_light
	body_entered.connect(collect)

func collect(body : Node2D):
	is_collected = true
	collected.emit()
	graphic.visible = false
	collision.set_deferred(&"disabled", true)
	collect_sound.play()
	if does_speed:
		body.velocity = set_speed * body.velocity.normalized()
	if coin_multiply:
		popup.scoreText.text = str(score_value + (coin_multiply_value * level.coin_multiplier))
		level.level_bonus += score_value + (coin_multiply_value * level.coin_multiplier)
		if level.coin_multiplier <= 9:
			level.coin_multiplier += 1
	else:
		popup.scoreText.text = str(score_value)
		level.level_bonus += score_value
	popup.popup()
