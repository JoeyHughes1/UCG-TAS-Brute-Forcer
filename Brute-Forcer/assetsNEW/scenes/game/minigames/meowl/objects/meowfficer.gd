extends Meowlnemy
class_name Meowfficer

static var self_scene = preload("uid://dwifbkmtuoabj")

var level : MeowlLevel
var player : PlayerMeowl

const SINE_WAVE_HEIGHT : float = 96.0;

const BULLET_SPAWN_TIME := 120
var bullet_timer := BULLET_SPAWN_TIME

var move_rate : float = 0.0
var time_factor : float = 1.0;

var time := 0.0;
var y0 : float;

static func initialize(pos : Vector2, rate : float, time : float, lvl : MeowlLevel, p : PlayerMeowl) -> Meowfficer:
	var m_enemy := self_scene.instantiate() as Meowfficer
	m_enemy.global_position = pos
	m_enemy.y0 = m_enemy.global_position.y
	m_enemy.move_rate = rate
	m_enemy.time_factor = time
	m_enemy.level = lvl
	m_enemy.player = p
	return m_enemy

func _ready():
	$AnimatedSprite2D.play(&"Fly")

func _physics_process(delta: float) -> void:
	if bullet_timer > 0:
		bullet_timer -= 1
	else:
		var e : MeowfficerProjectile = MeowfficerProjectile.initialize(player.global_position - global_position, global_position, self)
		$sfx_minimeowl.play()
		level.hazard_folder.add_child.call_deferred(e)
		bullet_timer = BULLET_SPAWN_TIME
	global_position.x -= move_rate
	time += delta * time_factor;
	global_position.y = y0 + sin(time) * SINE_WAVE_HEIGHT;
	if global_position.x < 0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerMeowl:
		body.hurt(10.0)
		kill()

#Switched to queue free on sound finished, so the sound could finish.
#func _on_explode_animation_finished() -> void:
	#queue_free()

func kill():
	bullet_timer = (2**63) - 1
	set_collision_layer_value(4, false)
	set_collision_mask_value(2, false)
	$feathers.emitting = true
	$AnimatedSprite2D.visible = false
	$explode.visible = true
	$explode.play()
	$sfx_explode.play()


func _on_sfx_explode_finished():
	queue_free()
