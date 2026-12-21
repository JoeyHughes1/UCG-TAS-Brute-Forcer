class_name LandMine
extends Node2D


var spent := false


func _ready() -> void:
	$AnimationPlayer.seek(randf_range(0.0,1.0))
	$AnimationPlayer.speed_scale = randf_range(0.2,0.6)

func _on_detector_body_entered(body: Node2D) -> void:
	if spent:
		return
	
	if body is HorseBoss:
		spent = true
		body.hit()
		explode()
	elif body is Player:
		spent = true
		body.level.death(Level.DEATH_TYPES.WALL_STUCK)
		explode()


func explode() -> void:
	$PointLight2D.hide()
	$Detector.monitoring = false
	$Sprite.hide()
	$Explosion.play(&"explode")
	await $Explosion.animation_finished
	queue_free()
