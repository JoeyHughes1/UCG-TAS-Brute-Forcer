class_name GlassSafeZone
extends Area2D


@export var single_use: bool = false


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.pause_glass = true


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		body.pause_glass = false
		if single_use:
			queue_free()
