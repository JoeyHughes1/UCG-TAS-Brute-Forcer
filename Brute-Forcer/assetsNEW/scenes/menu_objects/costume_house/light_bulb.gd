extends Node2D


@export var lit : bool = true:
	set(value):
		lit = value
		_lit_graphics.visible = lit
		_unlit_graphics.visible = not lit


@export_custom(0, "suffix:px") var cord_length : float = 96.0:
	set(value):
		cord_length = value
		_bulb.position = Vector2(0.0, cord_length)
		_cord.set_point_position(1, _bulb.position)


@export_group("Swinging", "swing_")
@export_range(0.0, 180.0, 1.0, "radians_as_degrees") var swing_max_angle : float
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:swings/s") var swing_speed : float


@export_group("Editor", "_editor_")
@export_custom(0, "", PROPERTY_USAGE_EDITOR) var _editor_preview : bool = false


@export_group("Internal References")
@export var _pivot : Node2D
@export var _bulb : Node2D
@export var _cord : Line2D
@export var _lit_graphics : Node2D
@export var _unlit_graphics : Node2D


@onready var _time_offset := randf()


func _process(delta: float) -> void:
	# swing back and forth
	var time := (float(Time.get_ticks_usec()) * 1e-6 * swing_speed) + (_time_offset / swing_speed)
	_pivot.rotation = swing_max_angle * sin(time * TAU)
