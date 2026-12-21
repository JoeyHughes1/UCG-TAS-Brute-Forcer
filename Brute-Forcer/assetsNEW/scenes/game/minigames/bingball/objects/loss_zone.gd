class_name BBLossZone
extends Area3D


func _init() -> void:
	collision_layer = 0
	collision_mask = 1 << 4
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is BBPinball:
		body.queue_free()
		BBPinballMachine.current.lose_ball()
