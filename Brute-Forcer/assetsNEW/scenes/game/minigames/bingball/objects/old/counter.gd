class_name Counter
extends Node


signal finished()


@export var count: int


func trigger() -> void:
	count -= 1
	if count == 0:
		finished.emit()
