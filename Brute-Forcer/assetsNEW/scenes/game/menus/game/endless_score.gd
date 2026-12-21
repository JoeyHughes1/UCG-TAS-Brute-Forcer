@tool
class_name EndlessScore
extends Resource


const NAME_LENGTH := 12


@export var name: String = "":
	set(value):
		name = value.left(NAME_LENGTH).to_upper()
		resource_name = name
		emit_changed()
@export var score: int = 0
@export var cleared: int = 0
