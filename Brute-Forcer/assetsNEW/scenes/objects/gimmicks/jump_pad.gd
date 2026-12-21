@tool
extends Area2D
class_name JumpPad

const DEBUG_LINE_LENGTH: float = 328.0

const JUMP_BOOST = 10.0

@export_range(-360.0, 360.0, 0.1, "radians_as_degrees") var direction := 0.0:
	set(value):
		direction = value
		if is_in_group("editorLevel"):
			direction = deg_to_rad(value)
		$arrow.rotation = direction + 0.5 * PI
		queue_redraw()
@export var speed_granted := 0.0:
	set(value):
		speed_granted = value
		if not is_inside_tree():
			await tree_entered
		if speed_granted > Player.STOP_SPEED:
			$arrow.frame = 1
@export var level : Level

func _ready() -> void:
	#if Engine.is_editor_hint():
		#EditorInterface.get_selection().selection_changed.connect(queue_redraw)
		#return
	if get_parent() is Level:
		level = get_parent()
	if level == null and owner is Level:
		level = owner
	elif level == null:
		level = Level.new()
	$Sprite2D.modulate = level.level_shade
	if speed_granted > Player.STOP_SPEED:
		$arrow.frame = 1

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.transition_to("PJump")
		call_deferred("player_jump", body)
		$jump.play()

func player_jump(body : Player):
	if body.velocity.length() <= body.STOP_SPEED:
		body.velocity = Vector2(body.STOP_SPEED, 0).rotated(direction)
	var speed := body.velocity.length() if speed_granted <= body.STOP_SPEED else speed_granted
	body.velocity = Vector2(speed + JUMP_BOOST, 0).rotated(direction)
	body.global_position = global_position

func _draw() -> void:
	pass
	#if Engine.is_editor_hint():
		#if EditorInterface.get_selection().get_selected_nodes().has(self):
			#draw_line(Vector2.ZERO, Vector2(DEBUG_LINE_LENGTH, 0.0).rotated(direction), Color.RED, 6.0)
			#draw_line(Vector2.ZERO, Vector2(DEBUG_LINE_LENGTH, 0.0).rotated(direction), Color.AQUA, 2.0)
