extends CharacterBody2D
class_name EnemyGolfer

static var self_scene = preload("uid://c73q1oqrfi3sc")

enum States {
	NORMAL = 0,
	DEAD = 1,
	FROZEN = 2
}

@onready var hitbox := $CollisionShape2D as CollisionShape2D

var level : UncannyLevel

const SCORE_VALUE = 100

const SPEED_MIN = 500
const SPEED_MAX = 1200
const STOP_SPEED = 20
const MAX_DRAG = 175
const FRIC_COEFF = 0.1
#const FRIC_COEFF = 0.5
const FRIC_POW = 1.06

const AVOID_SPREAD = PI / 6

var shot_cooldown := 2
var cooldown_timer := 0

var state : States
var ghost : PlayerGhost

static func initialize(lvl : UncannyLevel, pos : Vector2) -> EnemyGolfer:
	var golf := self_scene.instantiate() as EnemyGolfer
	golf.level = lvl
	golf.global_position = pos
	return golf

func _ready():
	pass

func _physics_process(delta: float) -> void:
	match state:
		States.NORMAL:
			if velocity != Vector2.ZERO:
				velocity = lerp(velocity, Vector2.ZERO, MAX_DRAG * pow(FRIC_COEFF / velocity.length(), FRIC_POW))
				if velocity.length() <= STOP_SPEED:
					velocity = Vector2.ZERO
			else:
				if cooldown_timer < shot_cooldown:
					cooldown_timer += 1
				else:
					if uncanny_in_range():
						var angle = randf_range(-AVOID_SPREAD, AVOID_SPREAD)
						velocity = ghost.global_position.direction_to(global_position).orthogonal().rotated(angle) * randf_range(SPEED_MIN, SPEED_MAX)
						if randi() % 2 == 0:
							velocity = -velocity
					else:
						velocity = Vector2.from_angle(randf() * TAU) * randf_range(SPEED_MIN, SPEED_MAX)
					cooldown_timer = 0
		States.FROZEN:
			pass
		_:
			velocity = Vector2.ZERO
	var collision_info = move_and_collide(velocity * delta * scale)
	if collision_info:
		var collider = collision_info.get_collider()
		if collider is EnemyGolfer:
			var temp = collider.velocity
			collider.collide_with_golfer(velocity)
			velocity = temp
		else:
			velocity = velocity.bounce(collision_info.get_normal())

func collide_with_golfer(vel : Vector2):
	velocity = vel

func uncanny_in_range():
	for i in $Detector.get_overlapping_bodies():
		if i is PlayerGhost:
			ghost = i
			return true
	ghost = null
	return false

func caught():
	hitbox.set_deferred(&"disabled", true)
	$Sprite2D.visible = false
	$Grave.visible = true
	state = States.DEAD
	level.golfers_left -= 1
	level.score += SCORE_VALUE
	level.time_elapsed += 1
