extends Area2D
class_name FakeGoal

@export var level : Level
@export var tiles_to_remove: TileMapLayer
@export var final_ghost : FinalGhost
@export var objects_to_show : Array[Node2D]
@export var sounds_to_play : Array[AudioStreamPlayer]

@onready var hitbox := $CollisionShape2D as CollisionShape2D
@export var popup : ScorePopup
@onready var dissolve: GPUParticles2D = $Dissolve

@export var canvas : CanvasModulate
@export var new_color : Color

@export var score_value := 500
var death_FX := "NULL"

func _on_body_entered(body: Node2D) -> void:
	if tiles_to_remove:
		tiles_to_remove.enabled = false
	if final_ghost and ((level.mode == Level.MODES.NORMAL and !level.test_mode and !Master.game_data.current_pthru.modifiers.easy_mode) or (level.mode == Level.MODES.ENDLESS)):
		final_ghost.active = true
		final_ghost.sfx_activate.play()
	#if fake_thinker:
		#fake_thinker.texture = Utils.skins[Master.save_data.current_gskin][0]
	for i in objects_to_show:
		i.visible = true
		if i is AnimatedSprite2D:
			i.play()
	for i in sounds_to_play:
		i.play()
	if canvas != null:
		canvas.color = new_color
	hitbox.set_deferred("disabled", true)
	body.velocity = Vector2.ZERO
	
	level.level_bonus += score_value
	popup.scoreText.text = str(score_value)
	popup.popup()
	
	$sound.play()
	
	dissolve.visible = true
	%DeadFlag.visible = true
	%Flag.visible = false
	dissolve.restart()
	dissolve.emitting = true
	var frac: float  = dissolve.process_material.get_shader_parameter(&"particle_lifetime_fraction")
	_set_dissolve_progress(0.0)
	
	var tween = create_tween()
	#tween.tween_interval(0.1)
	var duration = dissolve.lifetime * (1.0 - frac)
	tween.tween_method(_set_dissolve_progress, 0.0, 1.0, duration)
	tween.set_parallel()
	tween.tween_property(%DeadFlag, ^"region_rect:position:y", 512.0, duration)
	tween.tween_property(%DeadFlag, ^"offset:y", 512.0, duration)

func _set_dissolve_progress(value: float) -> void:
	dissolve.process_material.set_shader_parameter(&"progress", value)
