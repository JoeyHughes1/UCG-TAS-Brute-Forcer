extends Node2D
class_name MissileAttacker

@onready var sprite := $reticle as AnimatedSprite2D
@onready var explosion := $explosion as AnimatedSprite2D
@onready var hitbox := $AttackHitbox/CollisionShape2D as CollisionShape2D

@onready var ding := $ding as AudioStreamPlayer
@onready var boom := $boom as AudioStreamPlayer

const TOTAL_INTERVAL := 240
const ATTACK_INTERVAL := 180
const ATTACK_READY := 60

const HITBOX_TIME := 5

var level : Level
var player : Player

var attack_timer := TOTAL_INTERVAL
var hitbox_timer := 0

func _physics_process(delta: float) -> void:
	if attack_timer > 0:
		if attack_timer > ATTACK_INTERVAL:
			sprite.speed_scale = 0.0
		else:
			if attack_timer > ATTACK_READY:
				sprite.speed_scale = 1.0
				global_position = lerp(global_position, player.global_position, 0.2)
			else:
				if !ding.playing:
					ding.playing = true
				sprite.speed_scale = 2.0
		attack_timer -= 1
	else:
		ding.playing = false
		explosion.play()
		explosion.visible = true
		boom.play()
		hitbox_timer = HITBOX_TIME
		attack_timer = TOTAL_INTERVAL
	
	if hitbox_timer > 0:
		hitbox.disabled = false
		hitbox_timer -= 1
	else:
		hitbox.disabled = true

func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	level.death(Level.DEATH_TYPES.WALL_STUCK)
