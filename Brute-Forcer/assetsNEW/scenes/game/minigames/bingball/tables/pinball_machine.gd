class_name BBPinballMachine
extends Node3D


signal ball_released()
signal ball_lost()


enum MachineState {
	RELEASE_BALL,
	LAUNCH_BALL,
	PLAY,
}


@export var starting_balls: int = 3
@export var flavor_animations: Array[PackedScene] = []
@export var ball_spawn: Node3D
@export var camera_pivot: BBCameraPivot
@export var pinball_scene: PackedScene


static var current: BBPinballMachine = null

@onready var game := BingballGame.current

var balls: int:
	set(value):
		balls = value
		game.ball_counter.balls = balls

var state: MachineState = MachineState.RELEASE_BALL


func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	balls = starting_balls


func _input(event: InputEvent) -> void:
	if state == MachineState.RELEASE_BALL:
		if event.is_action_pressed(&"Click"):
			new_ball()


func new_ball() -> void:
	if balls <= 0:
		return
	
	var ball = pinball_scene.instantiate() as BBPinball
	ball.global_position = ball_spawn.global_position
	add_child(ball)
	camera_pivot.target = ball
	state = MachineState.LAUNCH_BALL
	balls -= 1
	ball_released.emit()


func lose_ball() -> void:
	state = MachineState.RELEASE_BALL
	ball_lost.emit()
	if balls <= 0:
		game.switch_scene(BingballGame.GameScenes.MENU)


func add_score(amount: int, popup_pos: Vector3 = Vector3.INF, popup_color: Color = Color.WHITE) -> void:
	if popup_pos.is_finite():
		var popup := PinballScorePopup.create(amount, popup_color, popup_pos)
		add_child(popup)


func play_flavor_animation(animation: int) -> void:
	if animation >= flavor_animations.size(): return
	
	for child in game.flavor_display.get_children():
		child.queue_free()
	
	var instance = flavor_animations[animation].instantiate()
	game.flavor_display.add_child(instance)


func _on_launcher_zone_entered(body: Node3D) -> void:
	if body is BBPinball:
		state = MachineState.LAUNCH_BALL

func _on_launcher_zone_exited(body: Node3D) -> void:
	if body is BBPinball:
		state = MachineState.PLAY
