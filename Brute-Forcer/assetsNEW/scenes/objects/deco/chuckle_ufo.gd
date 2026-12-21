extends AnimatedSprite2D

@export var event : Area2D
@export var anim : StringName
@export var speed := 2

var moving := false
var fade_out: bool = false

func _ready() -> void:
	if event != null:
		event.body_entered.connect(get_moving)
	play(anim)

func _physics_process(delta: float) -> void:
	if moving:
		global_position.x -= speed
	if global_position.x < 175: fade_out = true
	if fade_out:
		%Hover.volume_db -= 0.5

func get_moving(dummy):
	%Hover.play()
	moving = true
