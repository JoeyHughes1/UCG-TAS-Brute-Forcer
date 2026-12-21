extends Meowlnemy
class_name Meowling

var player : PlayerMeowl

static var self_scene = preload("uid://2kpijenipgsy")

static func initialize(pos : Vector2, target_pos : Vector2, p : PlayerMeowl, charge : float) -> Meowling:
	var m_baby := self_scene.instantiate() as Meowling
	m_baby.global_position = pos
	m_baby.target_position = target_pos
	m_baby.player = p
	m_baby.charge_delay = charge
	return m_baby

const SPEED : float = 450.0
var velocity := Vector2.ZERO

var target_position : Vector2
var charge_delay : float

var prep : bool = true

func _ready():
	$AnimatedSprite2D.play(&"Fly")
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_callback(charge).set_delay(charge_delay)

func _physics_process(delta: float) -> void:
	if prep:
		global_position = lerp(global_position, target_position, 0.1)
	else:
		global_position += velocity * delta
	
	if global_position.x < 0:
		queue_free()

func charge():
	prep = false
	velocity = (player.global_position - global_position).normalized() * SPEED

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerMeowl:
		body.hurt(10.0)
		kill()

#Switched to queue free on sound finished, so the sound could finish.
#func _on_explode_animation_finished() -> void:
	#queue_free()

func kill():
	set_collision_layer_value(4, false)
	set_collision_mask_value(2, false)
	$feathers.emitting = true
	$AnimatedSprite2D.visible = false
	$explode.visible = true
	$explode.play()
	$sfx_explode.play()


func _on_sfx_explode_finished():
	queue_free()
