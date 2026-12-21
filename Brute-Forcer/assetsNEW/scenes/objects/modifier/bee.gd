extends CharacterBody2D
class_name Bee

var ACCEL_NORMAL := randf_range(20.0, 50.0)
var LIMIT_NORMAL := randf_range(100.0, 1000.0)

var acceleration := ACCEL_NORMAL
var speed_limit := LIMIT_NORMAL
var direction := Vector2.ZERO

func _ready():
	$AnimatedSprite2D.speed_scale = randf_range(0.5, 2.5)

func _physics_process(delta: float) -> void:
	direction = (get_global_mouse_position() - global_position).normalized()
	velocity += direction * acceleration
	velocity = velocity.limit_length(speed_limit)
	move_and_slide()
	
	if velocity.x < 0:
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false

func buzz():
	$buzz.play()
