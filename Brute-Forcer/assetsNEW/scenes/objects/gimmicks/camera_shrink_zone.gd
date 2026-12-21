extends Area2D


@export var new_zoom: Vector2 = Vector2.ONE
@export var new_pos: Vector2
@export var zoom_time: float = 1.0
@export var camera: Camera2D
@export var new_collision: CollisionObject2D

@onready var key_stuff: Node2D = $"../keyStuff"

func _init() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		monitoring = false
		if key_stuff != null:
			key_stuff.queue_free()
		for child in new_collision.get_children():
			if child is CollisionShape2D:
				child.set_deferred(&"disabled", false)
		
		var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_parallel()
		tween.tween_property(camera, ^"zoom", new_zoom, zoom_time)
		tween.tween_property(camera, ^"position", new_pos, zoom_time)
