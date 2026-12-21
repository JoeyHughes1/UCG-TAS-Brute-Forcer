extends Area2D
class_name DogGoal

@export var dog_tiles : TileMapLayer
@export var level : Level

var taken := false

func _ready() -> void:
	if level == null and owner is Level:
		level = owner
	if level == null and get_parent() is Level:
		level = get_parent()
		for i in level.get_children():
			if i.name == "dogtiles":
				dog_tiles = i
	$AnimatedSprite2D.modulate = level.level_shade

func _on_body_entered(body: Node2D) -> void:
	if !taken and body is Dog:
		if body.winner:
			return
		body.goal = self
		body.hitbox.set_deferred(&"disabled", true)
		body.winner = true
		dog_win()

func dog_win():
	$DogWin.play()
	$Dog.play()
	taken = true
	dog_tiles.enabled = false
