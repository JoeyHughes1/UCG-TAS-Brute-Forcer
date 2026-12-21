extends CharacterBody2D
class_name HorseGoal

@export var level : BossLevel
@export var boss : HorseBoss
@export var next_goal : HorseGoal

@onready var horseboom := preload("res://assetsNEW/scenes/objects/deco/horse_explosion_fx.tscn") 

@onready var sprite := $AnimatedSprite2D as AnimatedSprite2D
@onready var hitbox := $Hitbox as Area2D
@onready var hitbox_area := $Hitbox/CollisionShape2D as CollisionShape2D

@onready var sfx_launch := $sfxLaunch as AudioStreamPlayer

signal activated
signal hit

@export var active := false :
	set = activate
var charging := false

const ACCEL_NORMAL = 10.0
const LIMIT_NORMAL = 800.0

var acceleration := ACCEL_NORMAL
var speed_limit := LIMIT_NORMAL
var direction := Vector2.ZERO

# Brute-forcer added vars
var _has_hit: bool = false
var is_sent_but_not_yet_hit: bool:
	get:
		return charging and not _has_hit
# end brute-forcer-added

func _ready() -> void:
	if level == null and owner is Level:
		level = owner
	activate(active)

func _physics_process(delta: float) -> void:
	var collision_info = move_and_collide(velocity * delta * scale)
	if charging:
		look_at(position + velocity)
		sprite.scale.x += 0.002
		sprite.scale.y -= 0.001
		direction = (boss.global_position - global_position).normalized()
		velocity += direction * acceleration
		velocity = velocity.limit_length(speed_limit)
		velocity *= 0.99
		if collision_info:
			sprite.scale = Vector2(0.376,0.368)
			velocity = velocity.bounce(collision_info.get_normal())
		

func _on_hitbox_body_entered(body: Node2D) -> void:
	var already_horsed := false
	if !charging and body is Player:
		$AnimatedSprite2D.play()
		sfx_launch.play()
		z_index += 1
		charging = true
		activated.emit()
		for b in hitbox.get_overlapping_bodies():
			if b == boss:
				already_horsed = true
				break
	if charging and (body == boss or already_horsed):
		if next_goal != null:
			next_goal.activate(true)
		_has_hit = true
		boss.hit()
		hit.emit()
		queue_free()

func activate(value : bool) -> void:
	active = value
	visible = value
	if sprite:
		sprite.visible = value
		hitbox_area.set_deferred(&"disabled", not value)
