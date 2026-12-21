extends Meowlnemy
class_name Meowlthhead

@onready var warning_sprite := $AnimatedSprite2D as AnimatedSprite2D
@export var afterimageScript : Script
const X_DESPAWN := -272

const SPEED_RATE := 0.1
const MIN_SPEED := 0.2
const MAX_SPEED := 5.0

var active : bool = false
var start_timer := 120
var speed := MAX_SPEED

static var self_scene =  preload("uid://dxoj4mpsdlt7q")
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D2

static func initialize(y_pos : float, tree : TreeHazard) -> Meowlthhead:
	var m := self_scene.instantiate() as Meowlthhead
	m.global_position = Vector2(768, tree.global_position.y + randf_range(-80, 80))
	return m

func _physics_process(delta: float) -> void:
	if active:
		if speed > 2:
			var afterimage = sprite.duplicate()
			afterimage.set_script(afterimageScript)
			afterimage.global_position = global_position + sprite.position
			afterimage.modulate.a = 0.7
			afterimage.shaky = true
			get_parent().add_child.call_deferred(afterimage)
		warning_sprite.visible = false
		global_position.x -= speed
		speed += SPEED_RATE
		if speed > MAX_SPEED:
			speed == MAX_SPEED
		if global_position.x < X_DESPAWN:
			queue_free()
	else:
		warning_sprite.visible = true
		if start_timer > 0:
			start_timer -= 1
		else:
			active = true
			set_collision_layer_value(4, true)
			set_collision_mask_value(2, true)

func kill():
	$feathersHit.emitting = true
	speed = MIN_SPEED

func kill2():
	$feathers.emitting = true
	set_collision_layer_value(4, false)
	set_collision_mask_value(2, false)
	$AnimatedSprite2D2.visible = false
	$explode.visible = true
	$sfx_warning.stop()
	$sfx_explode.play()
	$explode.play()

#Switched to queue free on sound finished, so the sound could finish.
#func _on_explode_animation_finished() -> void:
	#queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerMeowl:
		body.hurt(10.0)
		kill2()
	$sfx_warning.stop()


func _on_sfx_explode_finished():
	queue_free()
