@tool
class_name BBRailPath
extends Path3D


@export var color := Color.WHITE:
	set(value):
		if rail_material:
			rail_material.albedo_color = value
	get():
		if rail_material:
			return rail_material.albedo_color
		else:
			return Color.MAGENTA

@export_group("Internal References")
@export var end_funnel: Node3D
@export var rail_material: StandardMaterial3D


func _init() -> void:
	curve_changed.connect(_on_curve_changed)


func _ready() -> void:
	_on_curve_changed()


func _on_curve_changed() -> void:
	if curve.point_count > 0:
		var pos = curve.get_point_position(curve.point_count - 1)
		end_funnel.look_at_from_position(
			to_global(pos),
			to_global(pos - curve.get_point_out(curve.point_count - 1))
		)
