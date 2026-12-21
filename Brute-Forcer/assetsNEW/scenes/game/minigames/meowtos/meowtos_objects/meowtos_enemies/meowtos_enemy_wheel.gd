extends MeowtosObject
class_name MeowtosEnemyWheel

@export var nav: NavigationAgent2D
@export var pit_cast: ShapeCast2D

const ACCEL = 5.0
const WILL_TO_LIVE = 8.0
const LIMIT = 200.0

var direction := Vector2.ZERO

func _physics_process(delta):
	super._physics_process(delta)
	if playmode:
		nav.target_position = target.global_position
		var next_path_pos = nav.get_next_path_position()
		if knockback_timer > 0:
			knockback_timer -= 1
		elif !nav.is_target_reachable():
			velocity = lerp(velocity, Vector2.ZERO, 0.05)
			
			pit_cast.rotation = velocity.angle()
			pit_cast.force_shapecast_update()
			if pit_cast.is_colliding():
				velocity -= velocity.normalized() * WILL_TO_LIVE
		else:
			direction = (target.global_position - global_position).normalized()
			velocity += direction * ACCEL
			velocity = velocity.limit_length(LIMIT)
			
			pit_cast.rotation = velocity.angle()
			pit_cast.force_shapecast_update()
			if pit_cast.is_colliding():
				velocity -= velocity.normalized() * WILL_TO_LIVE

func death():
	set_collision_layer_value(3, false)
	set_collision_mask_value(2, false)
	set_collision_mask_value(3, false)
	super.death()
