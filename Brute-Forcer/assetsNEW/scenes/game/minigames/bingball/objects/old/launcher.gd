class_name PinballLauncher
extends Node2D


@export var active: bool = false
@export var min_scale: float
@export var pull_time: float
@export var max_scale: float
@export var launch_time: float

@export_group("Internal References")
@export var spring: Node2D


var tween: Tween = null


func _physics_process(delta: float) -> void:
	if active:
		if Input.is_action_just_pressed("Click"):
			tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
			tween.tween_property(spring, ^"scale:y", min_scale, pull_time)
		if Input.is_action_just_released("Click"):
			tween.kill()
			tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
			tween.tween_property(spring, ^"scale:y", max_scale, launch_time).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
