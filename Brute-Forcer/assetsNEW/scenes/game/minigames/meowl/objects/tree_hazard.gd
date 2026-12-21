extends Area2D
class_name TreeHazard

@export var level : MeowlLevel

static var self_scene =  preload("uid://bqsh0wfu54r3v")

var move_rate : float = 2.0

func _ready():
	global_position.y = randf_range(96.0, 416.0)

func _physics_process(delta: float) -> void:
	if level.game_active:
		global_position.x -= move_rate
		if global_position.x < 232:
			reset()

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerMeowl:
		body.hurt(15.0)
		set_collision_mask_value(2, false)

func reset():
	global_position.x = 792
	global_position.y = randf_range(96.0, 416.0)
	set_collision_mask_value(2, true)

func _on_area_entered(area: Area2D) -> void:
	if area is Meowlthhead:
		area.kill2()
