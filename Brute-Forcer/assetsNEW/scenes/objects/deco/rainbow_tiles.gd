extends Node
class_name RainbowTiles

@export var tiles : TileMapLayer
@export var prism_gate : PrismGate
@export var node_to_modulate : CanvasItem
@export var persist : bool = false

var high_shade
var mid_shade
var low_shade
var extra_shade

@export var color_change := 0.0

static var persistent_color_change := 0.0

func _ready() -> void:
	if persist:
		color_change = persistent_color_change
	if prism_gate != null:
		high_shade = prism_gate.shader.get_shader_parameter("HighShade")
		mid_shade = prism_gate.shader.get_shader_parameter("MidShade")
		low_shade = prism_gate.shader.get_shader_parameter("LowShade")
		extra_shade = prism_gate.shader.get_shader_parameter("ExtraShade")
	elif tiles != null:
		high_shade = tiles.material.get_shader_parameter("HighShade")
		mid_shade = tiles.material.get_shader_parameter("MidShade")
		low_shade = tiles.material.get_shader_parameter("LowShade")
		extra_shade = tiles.material.get_shader_parameter("ExtraShade")

func _physics_process(delta: float) -> void:
	color_change = fmod(color_change + 1/360.0, 1.0)
	if persist:
		persistent_color_change = color_change
	if tiles != null:
		tiles.material.set_shader_parameter("HighShade", Color.from_hsv(color_change, high_shade.s, high_shade.v, high_shade.a))
		tiles.material.set_shader_parameter("MidShade", Color.from_hsv(color_change, mid_shade.s, mid_shade.v, mid_shade.a))
		tiles.material.set_shader_parameter("LowShade", Color.from_hsv(color_change, low_shade.s, low_shade.v, low_shade.a))
		tiles.material.set_shader_parameter("ExtraShade", Color.from_hsv(color_change, extra_shade.s, extra_shade.v, extra_shade.a))
	if prism_gate != null:
		prism_gate.shader.set_shader_parameter("HighShade", Color.from_hsv(color_change, high_shade.s, high_shade.v, high_shade.a))
		prism_gate.shader.set_shader_parameter("MidShade", Color.from_hsv(color_change, mid_shade.s, mid_shade.v, mid_shade.a))
		prism_gate.shader.set_shader_parameter("LowShade", Color.from_hsv(color_change, low_shade.s, low_shade.v, low_shade.a))
		prism_gate.shader.set_shader_parameter("ExtraShade", Color.from_hsv(color_change, extra_shade.s, extra_shade.v, extra_shade.a))
	if node_to_modulate:
		node_to_modulate.modulate.h = color_change
