extends CharacterBody2D
class_name UEnemyTurret

@export var level : UncannyLevel
var bullet : PackedScene = preload("uid://cq6ndhge57msn")

@onready var anim := $Anim as AnimationPlayer

const SHOOT_COOLDOWN = 180
var shoot_timer := SHOOT_COOLDOWN

var shooting := false

func _physics_process(delta: float) -> void:
	if !shooting:
		if shoot_timer > 0:
			shoot_timer -= 1
		else:
			for i in $Detector.get_overlapping_bodies():
				if i is PlayerGhost:
					var shooting = true
					anim.play(&"Shoot")

func fire_volley(extra : float):
	for i in range(8):
		var b : UEnemyProjectile = bullet.instantiate()
		b.global_position = global_position
		b.speed = 5
		b.direction = Vector2.from_angle(i * (PI / 4) + extra)
		b.lifetime = 90
		level.add_child(b)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"Shoot":
		shoot_timer = SHOOT_COOLDOWN
		shooting = false
