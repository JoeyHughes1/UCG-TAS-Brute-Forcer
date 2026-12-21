extends Meowlnemy
class_name Meowligator

static var self_scene =  preload("uid://pdyjd4uyd65y")

static func initialize(pos : Vector2, rate : float) -> Meowligator:
	var m_gator := self_scene.instantiate() as Meowligator
	m_gator.global_position = pos
	m_gator.move_rate = rate
	return m_gator

var move_rate : float = 0.0
const RISE_VALUE := 10.0
const RISE_HAMPER := 2.0
var rising := false
var rise_rate : float = 0.0

var falling := false
var fall_accel := -RISE_HAMPER
const ACCEL_RATE := 0.25
const KNOCKBACK_RATE := 2.0

var hit_player := false

func _physics_process(delta: float) -> void:
	global_position.x -= move_rate
	if move_rate != 0.0 and global_position.x < 320:
		kill()
	if falling:
		fall_accel += ACCEL_RATE
		global_position.y += fall_accel
		global_position.x += KNOCKBACK_RATE
		$Sprite2D2.rotation_degrees += 0.25
	elif rising:
		global_position.y -= rise_rate
		if rise_rate != RISE_VALUE:
			rise_rate = lerp(rise_rate, RISE_VALUE, 0.2)
	if global_position.y < -256 or global_position.y > 640:
		queue_free()

func kill():
	set_collision_layer_value(4, false)
	move_rate = 0.0
	$AnimationPlayer.play(&"Attack")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	rise_rate = RISE_VALUE
	rising = true

func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body is PlayerMeowl and !hit_player:
		$sfx_bite.play()
		body.hurt(25.0)
		hit_player = true
		rise_rate = RISE_HAMPER
	elif body is PlayerMeowlProjectile:
		body.player.can_shoot = true
		body.queue_free()
		falling = true
	else:
		body.queue_free()
		rise_rate = RISE_HAMPER

func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	if area is not Meowligator:
		$blood.emitting = true
		$sfx_bite.play()
		area.queue_free()
		rise_rate = RISE_HAMPER
