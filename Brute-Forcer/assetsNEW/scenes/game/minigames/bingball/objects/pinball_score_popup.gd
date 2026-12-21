class_name PinballScorePopup
extends Node3D


@export var amount: int = 0
@export var color := Color.WHITE

@export_group("Internal References")
@export var _label: Label3D


static func create(amount: int, color: Color, pos: Vector3) -> PinballScorePopup:
	var instance = preload("pinball_score_popup.tscn").instantiate() as PinballScorePopup
	instance.amount = amount
	instance.color = color
	instance.global_position = pos
	return instance


func _ready() -> void:
	_label.text = str(amount)
	_label.modulate = color
