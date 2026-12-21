extends Ghost
class_name FinalGhost

var active := false

@onready var sfx_activate := $activate as AudioStreamPlayer

func _ready() -> void:
	super()
	acceleration = ACCEL_NORMAL
	speed_limit = LIMIT_NORMAL

func _physics_process(delta):
	if target != null:
		direction = (target.global_position - global_position).normalized()
	if active:
		velocity += direction * acceleration * scale
		velocity = velocity.limit_length(speed_limit * scale.x)
	
	move_and_slide()
	#var collision_info = move_and_collide(velocity * delta * scale)
	#if collision_info:
		#velocity = velocity.bounce(collision_info.get_normal())
