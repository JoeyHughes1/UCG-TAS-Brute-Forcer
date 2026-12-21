@tool
extends Area2D
class_name BingusBumper


@export var color: Color:
	set(value):
		color = value
		if not is_node_ready():
			await ready
		bumper_unlit.modulate = color
		bumper_lit.modulate = color
		bumper_lit.modulate.a = 0.0

@export var score: int

@export var bump_force: float = 600.0
@export var bump_scale: float = 1.5
@export var bump_speed: float = 30.0
@export var recover_time: float = 0.5


@onready var bumper_base: Sprite2D = %BumperBase
@onready var bumper_unlit: Sprite2D = %BumperUnlit
@onready var bumper_lit: Sprite2D = %BumperLit
#@onready var score_popup: ScorePopup = %ScorePopup


var can_bump: bool = true


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"bingus_ball") and can_bump:
		_try_bump(true)


func _try_bump(skip_check: bool = false) -> void:
	var will_bump = false
	if skip_check:
		will_bump = true
	else:
		for body in get_overlapping_bodies():
			if body.is_in_group(&"bingus_ball"):
				will_bump = true
				break
	
	if will_bump:
		can_bump = false
		_bump_bodies()
		bumper_lit.modulate.a = 1.0
		var tween = create_tween()
		tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		# bump
		tween.tween_property(bumper_base, ^"scale", Vector2(bump_scale, bump_scale), 1.0 / bump_speed)
		# recover
		tween.tween_property(bumper_base, ^"scale", Vector2.ONE, recover_time)
		tween.parallel().tween_property(bumper_lit, ^"modulate:a", 0.0, recover_time)
		tween.tween_property(self, ^"can_bump", true, 0.0)
		tween.tween_callback(_try_bump)


func _bump_bodies() -> void:
	for body in get_overlapping_bodies():
		BingusPinball.current.score += score
		if body is RigidBody2D and body.is_in_group(&"bingus_ball"):
			var dir = global_position.direction_to(body.global_position)
			body.apply_central_impulse(dir * bump_force)
