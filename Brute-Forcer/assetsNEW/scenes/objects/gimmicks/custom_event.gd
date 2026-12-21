extends Area2D
class_name CustomEvent

@export var graphic : AnimatedSprite2D
@export var sound_effect : AudioStreamPlayer
@export var target_folder : Node2D
@export var objects_to_make_visible : Array[Node]
@export var score_value := 0
@export var level : Level

func _ready() -> void:
	if level == null and owner is Level:
		level = owner

func _on_body_entered(body: Node2D) -> void:
	level.level_bonus += score_value
	if objects_to_make_visible.size() != 0:
		for i in objects_to_make_visible:
			i.visible = true
	if graphic != null:
		graphic.play()
		graphic.visible = true
	if sound_effect != null:
		sound_effect.play()
	queue_free()
