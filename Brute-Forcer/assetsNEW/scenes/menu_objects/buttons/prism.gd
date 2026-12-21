extends AnimatedSprite2D
class_name PrismVisual

const JUMP_HEIGHT := 12

var collected := false :
	set(val):
		collected = val
		var mat := material as ShaderMaterial
		mat.set_shader_parameter("blacked_out", not collected)
		if val and can_jump:
			offset.y = start_offset.y - JUMP_HEIGHT

var previously_collected := false :
	set(val):
		previously_collected = val
		var mat := material as ShaderMaterial
		mat.set_shader_parameter("mixed", previously_collected)

@export var can_jump := false
var start_offset := Vector2.ZERO

func _ready() -> void:
	collected = false
	previously_collected = false
	start_offset = offset

func _physics_process(delta: float) -> void:
	offset = offset.lerp(start_offset, 0.15)
