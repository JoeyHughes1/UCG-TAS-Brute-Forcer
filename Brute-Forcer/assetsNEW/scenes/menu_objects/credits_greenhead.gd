extends Area2D

@export var sprite : Sprite2D
@export var explosion : AnimatedSprite2D
@export var collision : CollisionShape2D
@export var audio : AudioStreamPlayer
@export var supercomputer : Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	audio.finished.connect(murder)
	supercomputer.frame = randi_range(0, 1)

func _on_body_entered(body : Node2D) -> void:
	if body is Player:
		sprite.visible = false
		explosion.visible = true
		explosion.play()
		collision.set_deferred(&"disabled", true)
		audio.play()
		supercomputer.frame = 2

func murder():
	queue_free()
