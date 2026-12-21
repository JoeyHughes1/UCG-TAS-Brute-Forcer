extends MeowtosObject
class_name MeowtosEnemyWeak

@export var nav: NavigationAgent2D

func _physics_process(delta):
	super._physics_process(delta)
	if playmode:
		nav.target_position = target.global_position
		var next_path_pos = nav.get_next_path_position()
		if knockback_timer > 0:
			knockback_timer -= 1
		elif !nav.is_target_reachable():
			velocity = Vector2.ZERO
		else:
			var direction := global_position.direction_to(next_path_pos)
			var angle := snappedf(direction.angle(), PI / 4)
			velocity = Vector2.RIGHT.rotated(angle) * speed

func death():
	set_collision_layer_value(3, false)
	set_collision_mask_value(2, false)
	set_collision_mask_value(3, false)
	super.death()
