@tool
@icon("res://assetsNEW/graphics/editor/peak.png")
class_name LivingCostume
extends Node2D


enum Behavior {
	STILL, ## Stands still, doing nothing.
	WALK_AND_JUMP, ## Walks to random positions within an area, possibly jumping.
	GHOST, ## Flys around within an area.
	FIGHT, ## Trades blows with another costume.
}


const BEHAVIOR_PROPERTY_PREFIXES: Dictionary[Behavior, String] = {
	Behavior.STILL: "b_still_",
	Behavior.WALK_AND_JUMP: "b_walk_jump_",
	Behavior.GHOST: "b_ghost_",
	Behavior.FIGHT: "b_fight_",
}


@export var costume_id: StringName

## Which behavior to use.
@export var behavior := Behavior.STILL:
	set(value):
		behavior = value
		notify_property_list_changed()
		queue_redraw()

@export_group("Walk And Jump", "b_walk_jump_")
## Range to walk around in.
@export var b_walk_jump_area: Vector2:
	set(value):
		b_walk_jump_area = value
		queue_redraw()
## Speed the costume should walk to a new position at.
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:px/s")
var b_walk_jump_walk_speed: float
## Time to wait before walking again.
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:s")
var b_walk_jump_wait_time: float
## Chance to jump after reaching a new position.
@export_range(0.0, 1.0, 0.01) var b_walk_jump_jump_chance: float
## Height to jump to.
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:px")
var b_walk_jump_jump_height: float
## Time the jump will take.
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:s")
var b_walk_jump_jump_time: float

@export_group("Ghost", "b_ghost_")
@export var b_ghost_area: Vector2:
	set(value):
		b_ghost_area = value
		queue_redraw()
@export var b_ghost_speed: Vector2

@export_group("Fight", "b_fight_")
@export var b_fight_opponent: LivingCostume
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:px/s")
var b_fight_walk_speed: float
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:px/s")
var b_fight_attack_speed: float
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:px/s")
var b_fight_attack_power_min: float
@export_range(0.0, 1.0, 0.01, "or_greater", "hide_slider", "suffix:px/s")
var b_fight_attack_power_max: float

@export_group("Internal References")
@export var button: Button
@export var _graphics: Node2D
@export var _sprite: Sprite2D
@export var _sound: AudioStreamPlayer
@export var _name: Label
@export var _animation: AnimationPlayer


var costume: Costume

var _ghost_noise: FastNoiseLite
var _ghost_seed: float

var _fight_started := false


func _ready() -> void:
	_sprite.light_mask = light_mask
	
	if Engine.is_editor_hint():
		return
	
	if not Utils.unlocked_costumes[costume_id]:
		queue_free()
	
	if costume_id == &"copycat":
		visible = false
		await get_tree().process_frame
		Utils.update_copycat()
		visible = true
	costume = Utils.costumes[costume_id]
	_name.text = tr(costume.name)
	_sprite.texture = costume.graphic
	_sprite.material = costume.material
	_sound.stream = costume.sound
	
	match behavior:
		Behavior.WALK_AND_JUMP:
			_start_walk_and_jump()
		Behavior.GHOST:
			_ghost_noise = FastNoiseLite.new()
			_ghost_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			_ghost_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
			_ghost_seed = randf() * 1_000_000.0
		Behavior.FIGHT:
			if b_fight_opponent and not _fight_started:
				_fight_started = true
				b_fight_opponent._fight_started = true
				_start_fight()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	match behavior:
		Behavior.GHOST:
			_graphics.position = Vector2(
				_ghost_noise.get_noise_1d(_ghost_seed + float(Time.get_ticks_msec()) * 1e-3 * b_ghost_speed.x),
				_ghost_noise.get_noise_1d(_ghost_seed - float(Time.get_ticks_msec()) * 1e-3 * b_ghost_speed.y)
			) * b_ghost_area * 0.5


func _start_walk_and_jump() -> void:
	var tween := create_tween()
	
	var new_pos := Vector2(
		randf_range(-b_walk_jump_area.x * 0.5, b_walk_jump_area.x * 0.5),
		randf_range(-b_walk_jump_area.y * 0.5, b_walk_jump_area.y * 0.5)
	)
	tween.tween_callback(_animation.play.bind(&"walk", 0.1, b_walk_jump_walk_speed / 32.0))
	tween.tween_property(
		_graphics, ^"position",
		new_pos,
		_graphics.position.distance_to(new_pos) / b_walk_jump_walk_speed
	).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_animation.play.bind(&"still", 0.1))
	
	if randf() < b_walk_jump_jump_chance:
		tween.tween_property(
			_graphics, ^"position:y",
			-b_walk_jump_jump_height,
			b_walk_jump_jump_time * 0.5
		)\
			.as_relative()\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(
			_graphics, ^"position:y",
			b_walk_jump_jump_height,
			b_walk_jump_jump_time * 0.5
		)\
			.as_relative()\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_BOUNCE)
	
	tween.tween_interval(b_walk_jump_wait_time)
	tween.tween_callback(_start_walk_and_jump)


func _start_fight() -> void:
	var tween := create_tween()
	var target_pos := b_fight_opponent.global_position
	var attack_time := global_position.distance_to(target_pos) / b_fight_attack_speed
	tween.tween_property(
		_graphics, ^"position",
		_graphics.to_local(target_pos),
		attack_time
	)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_property(_graphics, ^"position", Vector2.ZERO, attack_time * 2.0)\
		.set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(
		b_fight_opponent._graphics, ^"position",
		global_position.direction_to(target_pos) * randf_range(b_fight_attack_power_min, b_fight_attack_power_max),
		0.5
	)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(
		b_fight_opponent._graphics, ^"position",
		Vector2.ZERO,
		1.0
	)
	tween.tween_callback(b_fight_opponent._start_fight)


func _validate_property(property: Dictionary) -> void:
	if property.name.begins_with("b_"):
		if not property.name.begins_with(BEHAVIOR_PROPERTY_PREFIXES[behavior]):
			property.usage = PROPERTY_USAGE_NONE


func _draw() -> void:
	if not Engine.is_editor_hint(): return
	
	match behavior:
		Behavior.WALK_AND_JUMP:
			draw_rect(
				Rect2(-b_walk_jump_area * 0.5, b_walk_jump_area),
				Color(Color.PURPLE, 0.5), false, 2.0
			)
		Behavior.GHOST:
			draw_rect(
				Rect2(-b_ghost_area * 0.5, b_ghost_area),
				Color(Color.PURPLE, 0.5), false, 2.0
			)


func _on_button_pressed() -> void:
	Master.save_data.current_costume = costume_id
	Master.save_data.write_save()


func _on_button_mouse_entered() -> void:
	_name.show()


func _on_button_mouse_exited() -> void:
	_name.hide()
