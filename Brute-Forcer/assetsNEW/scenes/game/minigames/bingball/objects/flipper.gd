@tool
extends Node3D


@export var input_action: StringName
@export_custom(0, "radians_as_degrees") var start_angle: float:
	set(value):
		start_angle = value
		if Engine.is_editor_hint():
			rotating_node.rotation.y = start_angle
@export_custom(0, "radians_as_degrees") var activated_angle: float
@export var activation_time: float
@export var deactivation_time: float

@export_group("Internal References")
@export var rotating_node: Node3D
@export var body: AnimatableBody3D


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	
	var angle_span = absf(start_angle - activated_angle)
	if Input.is_action_pressed(input_action) and BBPinballMachine.current.state == BBPinballMachine.MachineState.PLAY:
		rotating_node.rotation.y = move_toward(rotating_node.rotation.y, activated_angle, angle_span * delta / activation_time)
	else:
		rotating_node.rotation.y = move_toward(rotating_node.rotation.y, start_angle, angle_span * delta / deactivation_time)
