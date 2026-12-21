@tool
extends Node2D


@export var size: Vector2:
	set(value):
		size = value
		if not is_inside_tree():
			await ready
		hitbox.scale = size
		particles.process_material.emission_box_extents = Vector3(size.x, size.y * 0.5, 0.0) * 0.5
		particles.position.y = size.y * 0.5
		gradient.scale = size / gradient.texture.get_size()

@export_group("Internal References")
@export var hitbox: Node2D
@export var particles: GPUParticles2D
@export var gradient: Sprite2D


func _on_ball_detector_body_entered(body: Node2D) -> void:
	if body is BingusBall:
		body.kill()
