extends Node2D
class_name WizardGhost

@export var level : Level
@export var boss_goals : Node2D
@export var boss : HorseBoss
@export var wind_anim : AnimationPlayer
@export var lights_out : CustomEvent
@export var spell_anim : AnimationPlayer

@onready var hat := $Hat as Sprite2D

var health := 4

func _ready() -> void:
	for i : HorseGoal in boss_goals.get_children():
		i.activated.connect(prepare_spell)
		i.hit.connect(cast_spell)

func prepare_spell():
	if health == 1:
		hat.frame = !hat.frame
	else:
		pass
	health -= 1

func cast_spell():
	match boss.health:
		3:
			wind_anim.play(&"wind")
			spell_anim.play(&"Wind")
			$AnimationPlayer.play(&"Cast")
		2:
			wind_anim.play(&"RESET")
			level.mirror_level = true
			level.camera.zoom.x = -level.camera.zoom.x
			level.camera.position.x = -128 / level.camera.zoom.x
			boss.defaultcamerazoom = Vector2(-256.0 / level.bounds, 256.0 /  level.bounds)
			level.player.transition_to("PMoving")
			level.player.click_pos = Vector2(-level.player.click_pos.x, level.player.click_pos.y)
			spell_anim.play(&"Mirror")
			$AnimationPlayer.play(&"Cast")
		1:
			level.mirror_level = false
			level.camera.zoom.x = -level.camera.zoom.x
			level.camera.position.x = -128 / level.camera.zoom.x
			boss.defaultcamerazoom = Vector2(256.0 / level.bounds, 256.0 /  level.bounds)
			#level.camera.zoom.x = -level.camera.zoom.x
			#level.camera.position.x = -128 / level.camera.zoom.x
			lights_out._on_body_entered(boss)
			level.player.transition_to("PMoving")
			level.player.click_pos = Vector2(-level.player.click_pos.x, level.player.click_pos.y)
			boss_goals.modulate = Color.DIM_GRAY
			spell_anim.play(&"Blind")
			$AnimationPlayer.play(&"Cast")
		0:
			$AnimationPlayer.play(&"Death")
		_:
			pass

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"Cast":
		$AnimationPlayer.play(&"Idle")
