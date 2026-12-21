class_name BingusPinball
extends Minigame


enum State {GAMEPLAY, LAUNCH, GAME_OVER}


static var current: BingusPinball = null


@export var balls_left: int:
	set(value):
		balls_left = value
		if not is_node_ready():
			await ready
		ball_count_label.text = "%d" % balls_left

@export var tier_height: float
@export var screen_limits: Array[float] = [-256, -1024, -1792]
@export var bingusball_scene: PackedScene

@export_group("Internal References")
@export var ball_spawn: Node2D
@export var camera: Camera2D
@export var launcher: PinballLauncher
@export var ball_count_label: Label
@export var score_label: Label

var ball: BingusBall

var tier: int = 0:
	set(value):
		tier = value
		camera.limit_top = screen_limits[tier]
		camera.limit_bottom = screen_limits[tier] + tier_height

var current_state: BingusPinball.State:
	set(new_state):
		current_state = new_state
		match new_state:
			State.LAUNCH:
				launcher.active = true
				for flipper: BingusFlipper in get_tree().get_nodes_in_group(&"pin_flipper"):
					flipper.active = false
			State.GAMEPLAY:
				launcher.active = false
				for flipper: BingusFlipper in get_tree().get_nodes_in_group(&"pin_flipper"):
					flipper.active = true


func _ready() -> void:
	play_music.emit(Master.Music.NONE)
	current = self
	spawn_ball()

func _exit_tree() -> void:
	current = null


func _physics_process(delta: float) -> void:
	super(delta)
	if ball.global_position.y < screen_limits[tier]:
		tier += 1
	if ball.global_position.y > screen_limits[tier] + tier_height:
		tier -= 1


func spawn_ball() -> void:
	tier = 0
	ball = bingusball_scene.instantiate() as BingusBall
	ball.global_position = ball_spawn.global_position
	ball.lost.connect(self._on_ball_lost)
	camera.target = ball
	add_child.call_deferred(ball)


func _on_ball_lost() -> void:
	if balls_left > 0:
		balls_left -= 1
		spawn_ball()
		current_state = State.LAUNCH
	else:
		current_state = State.GAME_OVER


func _on_ball_launch_detector_body_entered(body: Node2D) -> void:
	if body is BingusBall:
		current_state = State.GAMEPLAY
