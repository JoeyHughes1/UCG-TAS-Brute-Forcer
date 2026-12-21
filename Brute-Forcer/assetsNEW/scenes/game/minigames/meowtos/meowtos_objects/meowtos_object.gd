extends CharacterBody2D
class_name MeowtosObject

@export var stage : MeowtosStage
@export var sfx_bump : AudioStreamPlayer
@export var sfx_fall : AudioStreamPlayer

const COLLISION_STRENGTH := 135.0
const KNOCKBACK_TIME := 20

@export var weight := 0.0
##1 is no effect. Between 0 and 1 is less knockback, and over 1 is more knockback.
@export var dampner := 1.0

var target : MeowtosObject = null

var playmode := false
@export var mass := 0.0
@export var speed := 0.0
@export var score_value := 0
var knockback_timer := 0

signal died

func _ready():
	pass

func _physics_process(delta):
	var collision_info = move_and_collide(velocity * delta * scale)
	
	if collision_info:
		collide_with_player(collision_info.get_collider())
		collision_info.get_collider().collide_with_player(self)

func collide_with_player(other):
	velocity = other.global_position.direction_to(global_position) * COLLISION_STRENGTH * (other.weight / weight) * dampner
	knockback_timer = KNOCKBACK_TIME
	if sfx_bump != null:
		sfx_bump.play()

func death():
	velocity = Vector2.ZERO
	playmode = false
	if sfx_fall != null:
		sfx_fall.play()
	while scale > Vector2(0.2, 0.2):
		scale -= Vector2(0.01, 0.01)
		await get_tree().create_timer(0.01).timeout
	died.emit(score_value)
	$Sprite2D.visible = false
	
