@icon("res://mods/followers/follower_sprite.png")

extends Area2D
class_name CameraFollower

var lvl : Level
var segment_size : Vector2

var current_segment : Vector2i = Vector2i.ZERO

var OFFSET : Vector2 = Vector2.ONE * 256

var camera_initial_position : Vector2

var actually_in_level = false

# to expose to level editor
var smoothing : bool = false
var smoothing_speed : float = 10.0
var segment_size_x : float = 512
var segment_size_y : float = 512

func _ready() -> void:
	var parent : Node = get_parent()
	actually_in_level = parent is Level
	if not actually_in_level: return
	lvl = get_parent()

	#camera_initial_position = lvl.camera.position
	# yoinked from Level's ready event
	var zoom : Vector2 = Vector2(256.0 / lvl.bounds, 256.0 / lvl.bounds)
	if lvl.mirror_level: zoom.x = -zoom.x
	camera_initial_position = Vector2(-128 / zoom.x, 0)
	
	lvl.camera.position_smoothing_enabled = smoothing
	lvl.camera.position_smoothing_speed = smoothing_speed
	
	lvl.never_O_B = true
	lvl.always_O_B = false
	
	segment_size = Vector2i(segment_size_x, segment_size_y)
	
	current_segment = Vector2i(((lvl.player.position + OFFSET) / segment_size).floor())

func _process(delta: float) -> void:
	if not actually_in_level: return
	hide()
	current_segment = Vector2i(((lvl.player.position + OFFSET) / segment_size).floor())
	lvl.camera.position = (current_segment as Vector2 * segment_size) + camera_initial_position
