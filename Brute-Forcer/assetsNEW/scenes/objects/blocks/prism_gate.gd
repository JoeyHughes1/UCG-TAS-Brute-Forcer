@tool
extends Block
class_name PrismGate

#325 for FF Gate
#400 for CC Gate

@export var break_hitbox : Area2D
@export var break_hitbox_collision : CollisionShape2D

@export var prism_text : Label
@export var prism_number : int:
	set(value):
		prism_number = value
		if not is_node_ready():
			await ready
		prism_text.text = str(prism_number)

@export var shard_particles: Array[CPUParticles2D] = []

var _bulge_tween: Tween = null

func _ready():
	super._ready()
	if Master.game_data.current_pthru and Master.game_data.current_pthru.total_prisms >= prism_number:
		collision.set_deferred(&"disabled", true)
	break_hitbox_collision.shape = break_hitbox_collision.shape.duplicate()
	break_hitbox_collision.shape.size = size + Vector2(2.0, 2.0)
	for particles in shard_particles:
		particles.emission_rect_extents = size * 0.5

func hit(body : CharacterBody2D):
	pass

func _on_break_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		if Master.game_data.current_pthru and Master.game_data.current_pthru.total_prisms >= prism_number:
			_shatter()
		else:
			_too_poor()
			

func _shatter() -> void:
	$sfxShatter.play()
	break_hitbox_collision.set_deferred(&"disabled", true)
	$NinePatchRect.visible = false
	$PrismLock.visible = false
	for particles in shard_particles:
		particles.emitting = true
	await $sfxShatter.finished
	queue_free()

func _too_poor() -> void:
	$sfxTooPoor.play()
	#$PrismLock.scale = Vector2(1.5, 1.5)
	if _bulge_tween:
		_bulge_tween.kill()
	_bulge_tween = create_tween()
	_bulge_tween.set_trans(Tween.TRANS_CUBIC)
	_bulge_tween.tween_property($PrismLock, ^"scale", Vector2(1.5, 1.5), 0.0625)
	_bulge_tween.tween_property($PrismLock, ^"scale", Vector2.ONE, 0.25)
