extends CanvasLayer
class_name UncannyHUD

@export var level : UncannyLevel
@export var minimap : Node2D
@export var map_golfers : Node2D
@export var map_radius : float

@onready var scoring := $Score as RichTextLabel
@onready var timer := $Timer as Label
@onready var remaining := $Remaining as Label
@onready var round_text := $Round/Label as Label
@onready var round_anim := $AnimationPlayer as AnimationPlayer

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"RoundStarting":
		level.round_start()
		$AnimationPlayer.play(&"RoundStart")
