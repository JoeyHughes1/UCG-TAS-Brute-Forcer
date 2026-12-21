extends Node3D


@export var pulled_scale: float = 0.5
@export var pull_time: float = 1.0
@export var spring_time: float = 0.25
@export var pull_action: StringName

@export_group("Internal References")
@export var scaled_node: Node3D


func _physics_process(delta: float) -> void:
	var span = 1.0 - pulled_scale
	if Input.is_action_pressed(pull_action) and BBPinballMachine.current.state == BBPinballMachine.MachineState.LAUNCH_BALL:
		scaled_node.scale.z = move_toward(scaled_node.scale.z, pulled_scale, span * delta / pull_time)
	else:
		scaled_node.scale.z = lerp(scaled_node.scale.z, 1.0, delta / spring_time)
