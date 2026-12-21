extends Area2D
class_name Goal

@export var level : Level
@export var has_flag : bool = true

func _ready() -> void:
	if level == null and owner is Level:
		level = owner
	if get_parent() is Level:
		level = get_parent()
	if !has_flag:
		$Flag.visible = false
	$Flag.modulate = level.level_shade

func _on_body_entered(body: Node2D):
	if body is Player:
		if body.state == body.get_node("States/PWin"):
			return
		body.goal = self
		level.win()
