extends Node2D
var velocity = Vector2(randf_range(1,5),-randf_range(-1,3))
var player : PlayerMeowl
var speed = 0.0
var yum = false
func _physics_process(delta: float) -> void:
	if yum:
		return
	position += velocity
	speed += 0.01

	velocity.x = clamp(velocity.x,-10,10)
	velocity.y = clamp(velocity.y,-10,10)
	if player.position.x < position.x:
		velocity.x -= speed
	else:
		velocity.x += speed
	if player.position.y > position.y:
		velocity.y += speed
	else:
		velocity.y -= speed
	if position.distance_to(player.position) < 32:
		yum = true
		$blood.emitting = false
		player.heal()
		$sfx_yum.play()


func _on_blood_finished() -> void:
	queue_free()
