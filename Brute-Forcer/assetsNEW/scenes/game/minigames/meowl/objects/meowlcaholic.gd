extends Meowlnemy
class_name Meowlcaholic

static var self_scene =  preload("uid://cc4xktovdhrwi")

const SINE_WAVE_HEIGHT : float = 96.0;

var move_rate : float = 0.0
var time_factor : float = 1.0;

var time := 0.0;
var y0 : float;

static func initialize(pos : Vector2, rate : float, time : float) -> Meowlcaholic:
	var m_enemy := self_scene.instantiate() as Meowlcaholic
	m_enemy.global_position = pos
	m_enemy.y0 = m_enemy.global_position.y
	m_enemy.move_rate = rate
	m_enemy.time_factor = time
	return m_enemy

func _ready():
	$AnimatedSprite2D.play(&"Fly")

func _physics_process(delta: float) -> void:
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
	set_collision_layer_value(4, false)
	set_collision_mask_value(2, false)
	$feathers.emitting = true
	$AnimatedSprite2D.visible = false
	$explode.visible = true
	$sfx_explode.play()
	$explode.play()


func _on_sfx_explode_finished():
	queue_free()
