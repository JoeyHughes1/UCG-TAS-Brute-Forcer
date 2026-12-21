class_name Oncoming
extends Node2D


@export_custom(0, "suffix:px/s") var speed: float
@export_custom(0, "suffix:px") var spawn_offset: float
@export var screen_edge: float
@export var kill_edge: float
@export var level: Level
@export var coaster_starter: CoasterStarter

var slot_count: int:
	get():
		return get_child_count()


func has_ghost_off_screen(slot: int) -> bool:
	var parent := get_child(slot)
	for child in parent.get_children():
		if child is Ghost:
			if child.global_position.x > screen_edge:
				return true
	return false


func has_coin_off_screen(slot: int) -> bool:
	var parent := get_child(slot)
	for child in parent.get_children():
		if child is Collectible:
			if child.global_position.x > screen_edge:
				return true
	return false


func spawn(object: Node2D, slot: int) -> void:
	var parent := get_child(slot) as Node2D
	object.set(&"level", level)
	object.position = Vector2(spawn_offset, 0.0)
	if object is Collectible:
		object.collected.connect(coaster_starter._on_coin_collected)
	parent.add_child(object)


func _physics_process(delta: float) -> void:
	for slot in get_children():
		for child in slot.get_children():
			if child is Node2D:
				child.global_position.x += speed * delta
				if child.global_position.x <= kill_edge:
					child.queue_free()
