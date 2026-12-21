extends Polygon2D


@export var collision_parent: CollisionObject2D


func _ready() -> void:
	if collision_parent:
		var col_poly := CollisionPolygon2D.new()
		col_poly.polygon = polygon
		col_poly.global_position = global_position
		collision_parent.add_child(col_poly)
