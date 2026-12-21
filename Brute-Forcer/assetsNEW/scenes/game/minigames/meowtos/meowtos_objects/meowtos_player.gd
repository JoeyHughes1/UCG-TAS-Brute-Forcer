extends MeowtosObject
class_name MeowtosPlayer

@export var sfx_jump : AudioStreamPlayer

var jump_timer := 0

func _ready():
	super._ready()

func _physics_process(delta):
	super._physics_process(delta)
	if jump_timer > 0:
		jump_timer -= 1
	
	if playmode:
		if knockback_timer > 0:
			knockback_timer -= 1
		else:
			if $AnimationPlayer.current_animation != "Jump":
				if jump_timer <= 0 and Input.is_action_just_pressed("RightClick"):
					jump()
				else:
					velocity = stage.parent.joystick.pos_vector * speed
	

func jump():
	$AnimationPlayer.play("Jump")
	if sfx_jump != null:
		sfx_jump.play()

func death():
	set_collision_layer_value(2, false)
	set_collision_mask_value(1, false)
	set_collision_mask_value(3, false)
	super.death()

func _on_animation_player_animation_finished(anim_name):
	if anim_name == "Jump":
		pass
	pass
