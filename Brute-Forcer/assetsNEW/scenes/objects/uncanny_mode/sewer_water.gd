extends Polygon2D


@export_group("Internal References")
@export var collision: CollisionPolygon2D


func _ready() -> void:
	collision.polygon = polygon


func _on_ghost_detector_body_entered(body: Node2D) -> void:
	if body is PlayerGhost:
		body.water_pits += 1


func _on_ghost_detector_body_exited(body: Node2D) -> void:
	if body is PlayerGhost:
		body.water_pits -= 1
