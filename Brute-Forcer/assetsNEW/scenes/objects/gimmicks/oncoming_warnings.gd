extends Node2D


@export var oncoming: Oncoming
@export var ghosts: Node
@export var coins: Node


func _physics_process(delta: float) -> void:
	for slot in oncoming.slot_count: 
		if !ghosts.get_child(slot).visible:
			ghosts.get_child(slot).scale = Vector2(1.5,1.5)
		else:
			ghosts.get_child(slot).scale = lerp(ghosts.get_child(slot).scale,Vector2(1,1),0.1)
		if !coins.get_child(slot).visible:
			coins.get_child(slot).scale = Vector2(1.5,1.5)
		else:
			coins.get_child(slot).scale = lerp(coins.get_child(slot).scale,Vector2(1,1),0.1)
		ghosts.get_child(slot).visible = oncoming.has_ghost_off_screen(slot)
		coins.get_child(slot).visible = oncoming.has_coin_off_screen(slot)
