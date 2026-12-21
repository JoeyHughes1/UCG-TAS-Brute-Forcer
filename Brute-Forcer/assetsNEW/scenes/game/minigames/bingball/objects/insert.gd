@tool
class_name BBInsert
extends Node3D


@export var enabled := false:
	set(value):
		enabled = value
		light.material_override = lit_material if enabled else unlit_material
@export var size := Vector2.ONE:
	set(value):
		if not is_inside_tree(): await tree_entered
		scale_node.scale = Vector3(value.x, 1.0, value.y)
	get(): return Vector2(scale_node.scale.x, scale_node.scale.z)
@export var overlay: Texture2D:
	set(value):
		overlay_material.albedo_texture = value
		overlay_material.albedo_color = Color.WHITE if value else Color.TRANSPARENT
	get(): return overlay_material.albedo_texture
@export var light_mask: Texture2D:
	set(value):
		lit_material.albedo_texture = value
		unlit_material.albedo_texture = value
	get(): return lit_material.albedo_texture
@export var lit_color := Color.WHITE:
	set(value): lit_material.albedo_color = value
	get(): return lit_material.albedo_color
@export var unlit_color := Color.GRAY:
	set(value): unlit_material.albedo_color = value
	get(): return unlit_material.albedo_color

@export_group("Internal References")
@export var scale_node: Node3D
@export var light: MeshInstance3D
@export var overlay_material: StandardMaterial3D
@export var lit_material: StandardMaterial3D
@export var unlit_material: StandardMaterial3D
