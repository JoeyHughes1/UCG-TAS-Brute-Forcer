extends Area2D
class_name UEnemyProjectile

var direction : Vector2
var speed : float
var lifetime : int

func _physics_process(delta: float) -> void:
	global_position += direction.normalized() * speed
	if lifetime > 0:
		lifetime -= 1
	else:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerGhost:
		body.damage(20)
		queue_free()
