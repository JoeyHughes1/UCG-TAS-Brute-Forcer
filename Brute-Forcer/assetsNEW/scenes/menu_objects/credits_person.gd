@tool
extends Area2D
class_name CreditsPerson

signal dialog_triggered(dialog_key : String, person : CreditsPerson)


@export var dialog_key: String
@export var anims: SpriteFrames:
	set(value):
		anims = value
		_sprite.sprite_frames = value
@export var sprite_scale : Vector2 = Vector2(1.0, 1.0):
	set(value):
		sprite_scale = value
		_sprite.scale = value

@export_group("Internal References")
@export var _sprite: AnimatedSprite2D

var shocked = false
var peace = false

func _ready() -> void:
	_sprite.play(&"Idle")

func shock():
	_sprite.play(&"Shock")
	shocked = true
	$OuchDetector/CollisionShape2D.set_deferred("disabled",true)

func therapy():
	shocked = false
	_sprite.play(&"Idle")
	var time = Time.get_time_dict_from_system()
	if time["hour"] > 5 && time["hour"] < 12:
		peace = true
		global_position = Vector2(888,432)
		dialog_key = "MENU_CreditsRobertSlime_Meditation"
	else:
		global_position = Vector2(896,360)
		dialog_key = "MENU_CreditsRobertSlime_Therapy"

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.velocity = Vector2.ZERO
		#Speak dialogue
		if shocked == false:
			if peace == false: $Talk.play()
			dialog_triggered.emit(dialog_key, self)
		else:
			#Dialogue for shocked roberts
			dialog_triggered.emit(dialog_key + "_T", self)


func _on_ouch_detector_body_entered(body: Node2D) -> void:
	if body is Player:
		$Hurt.play()
		dialog_triggered.emit(dialog_key + "_O", self)
		_sprite.play(&"Hurt")
		_sprite.frame = 0
		_sprite.frame_progress = 0.0


func _on_sprite_2d_animation_finished() -> void:
	_sprite.play(&"Idle")
