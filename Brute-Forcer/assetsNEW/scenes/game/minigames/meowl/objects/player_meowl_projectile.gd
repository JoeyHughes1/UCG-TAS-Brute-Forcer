extends CharacterBody2D
class_name PlayerMeowlProjectile

static var self_scene = preload("uid://d1nsakullej2h")
@onready var breakFx = preload("uid://bbe4i2kji0620")
@onready var lifeFx = preload("uid://devnxa204ik4m")
const SPEED : float = 650.0

var player : PlayerMeowl
var has_broken: bool = false
@onready var sprite: Sprite2D = $Sprite2D
@export var afterimageScript : Script
static func initialize(dir : Vector2, pos : Vector2, p : PlayerMeowl) -> PlayerMeowlProjectile:
	var m_proj := self_scene.instantiate() as PlayerMeowlProjectile
	m_proj.velocity = dir.normalized() * SPEED
	m_proj.global_position = pos
	m_proj.player = p
	return m_proj

func _physics_process(delta: float) -> void:
	var afterimage = sprite.duplicate()
	afterimage.set_script(afterimageScript)
	afterimage.global_position = global_position + sprite.position
	afterimage.modulate.a = 0.4
	get_parent().add_child.call_deferred(afterimage)
	var collision_info = move_and_collide(velocity * delta * scale)
	if global_position.x < 232 or global_position.x > 792 or global_position.y < -24 or global_position.y > 536:
		player.can_shoot = true
		player.sfx_break.play()
		queue_free()
	$Sprite2D.rotation += PI / 8

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area is Meowlnemy:
		var fx = breakFx.instantiate()
		get_parent().add_child.call_deferred(fx)
		fx.global_position = global_position 
		area.kill()
		player.can_shoot = true
		if player.health_drain == true:
			var lfx = lifeFx.instantiate()
			lfx.player = player
			get_parent().add_child.call_deferred(lfx)
			lfx.global_position = global_position 
		queue_free()
