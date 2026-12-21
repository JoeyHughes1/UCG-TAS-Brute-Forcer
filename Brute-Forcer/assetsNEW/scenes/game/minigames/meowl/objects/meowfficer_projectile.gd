extends CharacterBody2D
class_name MeowfficerProjectile

static var self_scene = preload("uid://bwkm60eel61ee")

@export var afterimageScript : Script
@onready var sprite: Sprite2D = $Sprite2D

const SPEED : float = 325.0

var enemy : Meowfficer

var shoot_buffer := false

static func initialize(dir : Vector2, pos : Vector2, e : Meowfficer) -> MeowfficerProjectile:
	var m_proj := self_scene.instantiate() as MeowfficerProjectile
	m_proj.velocity = dir.normalized() * SPEED
	m_proj.global_position = pos
	m_proj.enemy = e
	return m_proj

func _physics_process(delta: float) -> void:
	var afterimage = sprite.duplicate()
	afterimage.set_script(afterimageScript)
	afterimage.global_position = global_position + sprite.position
	afterimage.modulate.a = 0.4
	get_parent().add_child.call_deferred(afterimage)
	var collision_info = move_and_collide(velocity * delta * scale)
	if global_position.x < 232 or global_position.x > 792 or global_position.y < -24 or global_position.y > 536:
		queue_free()
	$Sprite2D.rotation += PI / 8

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is PlayerMeowl:
		body.hurt(10.0)
		queue_free()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area is Meowfficer:
		if shoot_buffer:
			area.kill()
			queue_free()
		else:
			shoot_buffer = true
	elif area is Meowlnemy:
		area.kill()
		queue_free()
