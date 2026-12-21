extends CharacterBody2D
class_name PlayerMeowl

#Meanowl

@export var level : MeowlLevel

const HEAL_RATE = 0.02
const HEALTH_MAX = 100.0
const WALL_DAMAGE = 5.0
const JUMP_FORCE = -260.0

var flight_mode = false
var dead_mode = false
signal game_start
signal died

var health : float = 100.0
var can_shoot := true

var health_drain := true # health drain mode
@onready var feathers: GPUParticles2D = $feathers

var weary := false

@onready var sfx_break := $sfx_break

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	$RayCast2D.global_rotation = global_position.angle_to_point(get_global_mouse_position())
	if $RayCast2D.is_colliding():
		$RayCast2D/Line2D.points[1] =  Vector2( ($RayCast2D.get_collision_point() - $RayCast2D.global_position).x,0)
	else:
		$RayCast2D/Line2D.points[1] = Vector2(400,0)
	$AnimatedSprite2D.modulate.r = move_toward($AnimatedSprite2D.modulate.r,1.0,0.1)
	if health > HEALTH_MAX:
		health = HEALTH_MAX
	else:
		if weary:
			health -= HEAL_RATE
		else:
			health += HEAL_RATE
	
	$AnimatedSprite2D.rotation = lerpf($AnimatedSprite2D.rotation, 0, 0.05)
	
	if Input.is_action_just_pressed("Click") and !dead_mode:
		if flight_mode == false:
			flight_mode = true
			game_start.emit()
			$RayCast2D.visible = true
		$AnimatedSprite2D.rotation += PI / 12
		velocity.y = JUMP_FORCE
		$sfx_fly.play()
	if flight_mode and can_shoot and Input.is_action_just_pressed("RightClick"):
		var p : PlayerMeowlProjectile = PlayerMeowlProjectile.initialize(get_global_mouse_position() - global_position, global_position, self)
		$sfx_throw.play()
		level.hazard_folder.add_child.call_deferred(p)
		can_shoot = false
	
	if flight_mode == true:
		velocity.y += 10.0
		$AnimatedSprite2D.play("Fly")
	else:
		$AnimatedSprite2D.play("Idle")
	
	var collision_info = move_and_collide(velocity * delta * scale)
	if collision_info:
		var collider = collision_info.get_collider()
		if collider is StaticBody2D:
			velocity = velocity.bounce(collision_info.get_normal())
			hurt(WALL_DAMAGE)

func _on_explode_animation_finished() -> void:
	died.emit()

# this is what blood does.
func heal():
	health += 1
	$AnimatedSprite2D.modulate.r += 1

func hurt(damage : float):
	feathers.emitting = true
	health -= damage
	if health <= 0:
		dead_mode = true
		$CollisionShape2D.set_deferred("disabled", true)
		$explode.play()
		$explode.visible = true
		$sfx_explode.play()
	else:
		$sfx_hurt.play()
