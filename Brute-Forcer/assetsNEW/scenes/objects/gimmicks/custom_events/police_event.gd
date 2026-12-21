extends CustomEvent

## Police Event
## Spawns an Enemy or an Enemy Spawner

## If a spawner should be spawned, set this scene to a BaddieSpawner.
@export var spawner : PackedScene
@export var spawner_value : int

## Set enemy_to_spawn regardless
@export var enemy_to_spawn : PackedScene
## Spawner Properties
@export var spawn_rate : int
@export var spawn_countdown : int
@export var max_baddies : int = 0

## Enemy Properties
@export var b_direction := Vector2.ZERO
@export var b_speed : int
@export var b_score_value := 0
@export var b_rotate : float
@export var b_target : Player
@export var e_position : Vector2

func _on_body_entered(body: Node2D) -> void:
	if spawner != null:
		var e := spawner.instantiate() as Spawner
		e.score_value = spawner_value
		e.enemy_to_spawn = enemy_to_spawn
		e.spawn_rate = spawn_rate
		e.spawn_countdown = spawn_countdown
		e.max_baddies = max_baddies
		e.b_direction = b_direction
		e.b_speed = b_speed
		e.b_score_value = b_score_value
		e.b_rotate = b_rotate
		e.b_target = b_target
		e.enemy_folder = target_folder
		e.global_position = e_position
		e.level = level
		target_folder.call_deferred("add_child", e)
	else:
		var e := enemy_to_spawn.instantiate() as Baddie
		e.direction = b_direction
		e.speed = b_speed
		e.score_value = b_score_value
		e.rotate = b_rotate
		e.target = b_target
		e.level = level
		e.global_position = e_position
		target_folder.call_deferred("add_child", e)
	super(body)
