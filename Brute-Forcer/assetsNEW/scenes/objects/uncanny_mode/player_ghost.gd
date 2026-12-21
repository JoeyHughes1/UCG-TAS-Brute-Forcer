extends CharacterBody2D
class_name PlayerGhost

@export var level : UncannyLevel

const CHARGE_TIME := 240
const CHARGE_MULT := 2.0

var active := true
var dead := false
var health := 100
var supercharge := 3
var charge_timer := 0

var mouse_pos := Vector2.ZERO
var previous_mouse_pos := Vector2.ZERO
var mouse_speed := Vector2.ZERO

var water_pits := 0:
	set(value):
		water_pits = maxi(0, value)

func _ready() -> void:
	get_viewport().warp_mouse(get_viewport().size * 0.5)

func _physics_process(delta: float) -> void:
	if active:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		velocity = lerp(velocity, (mouse_speed * 25 * (int(charge_timer > 0) + 1)), 0.01)
		mouse_speed = Vector2.ZERO
		if charge_timer > 0:
			charge_timer -= 1
			$Sprite2D.self_modulate = Color(4, 1, 4, 1)
		else:
			$Sprite2D.self_modulate = Color(1, 1, 1, 1)
			if Input.is_action_just_pressed("RightClick") and supercharge > 0:
				supercharge -= 1
				charge_timer = CHARGE_TIME
		if water_pits > 0:
			velocity = lerp(velocity, Vector2.ZERO, 0.05)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		velocity = lerp(velocity, Vector2.ZERO, 0.1)
	var collision_info = move_and_collide(velocity * delta * scale)
	
	if health < 100:
		health += 1
	

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_speed += event.xformed_by(get_viewport().get_final_transform()).relative
	

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is EnemyGolfer:
		body.caught()

func damage(dmg : int):
	if charge_timer <= 0:
		health -= dmg
