extends Area2D
class_name EasyModeBed

@export var HUD_to_anim : CanvasLayer
@export var sleepy_effect : ColorRect
@export var fog : GPUParticles2D
var target : Player
var doEffect := false

func _ready() -> void:
	sleepy_effect.material.set("shader_parameter/alpha",0.0) 
	sleepy_effect.material.set("shader_parameter/sleepy",0.0) 

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		doEffect = true
		body.z_index = 6
		body.velocity = Vector2.ZERO
		body.transition_to("PCustom")
		target = body
		HUD_to_anim.cutscene_play()

func _physics_process(delta: float) -> void:
	if target != null:
		target.global_position = lerp(target.global_position, global_position, 0.1)
	if doEffect:
		fog.emitting = false
		sleepy_effect.material.set("shader_parameter/alpha",lerp(sleepy_effect.material.get("shader_parameter/alpha"),1.0,0.002)) 
		sleepy_effect.material.set("shader_parameter/sleepy",lerp(sleepy_effect.material.get("shader_parameter/sleepy"),1.0,0.001)) 
