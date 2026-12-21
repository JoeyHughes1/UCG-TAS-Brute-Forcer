extends CharacterBody2D
class_name Bart

signal die

@onready var sprite = $bart as Sprite2D

var bashable := false
var bashed := false

var WING_TIME := 0
var wing_timer := 0

func _ready() -> void:
	WING_TIME = randi_range(3, 10)
	var bart_color := randf_range(0.0, 1.0)
	sprite.material = sprite.material.duplicate()
	sprite.material.set_shader_parameter("MidShade", Color.from_hsv(bart_color, 0.5, 1.0, 1.0))
	sprite.material.set_shader_parameter("ExtraShade", Color.from_hsv(bart_color, 1.0, 0.5, 1.0))

func _physics_process(delta):
	if wing_timer > WING_TIME:
		sprite.frame = !sprite.frame
		wing_timer = 0
	else:
		wing_timer += 1
	var collision_info := move_and_collide(velocity * delta)
	if collision_info:
		velocity = velocity.bounce(collision_info.get_normal())
	if !bashed and Input.is_action_just_pressed("Click") and bashable:
		hit()

func hit():
	bashed = true
	velocity = Vector2.ZERO
	die.emit()
	$ow.play()
	$bart.visible = false
	$explode.visible = true
	$explode.play()

func _on_explode_animation_finished() -> void:
	queue_free()

func _on_clickbox_mouse_entered() -> void:
	bashable = true

func _on_clickbox_mouse_exited() -> void:
	bashable = false
