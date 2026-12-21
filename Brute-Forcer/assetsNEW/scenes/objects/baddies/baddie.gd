extends CharacterBody2D
class_name Baddie

signal on_death

const DESPAWN_RADIUS := 128
var dead := false

@export var death_sound : AudioStreamPlayer
@export var horn_sound : AudioStreamPlayer
@export var death_sound_pitch : Vector2
@export var graphic : AnimatedSprite2D
@export var collision : CollisionShape2D
@export var popup : ScorePopup
@export var death_FX : String
@export var do_thought : String

@export var direction := Vector2.ZERO
@export var speed : int
@export var score_value := 0
@export var rotate : float

@export var level : Level

##Chases the player if set to true
@export var chaser := false
##Only used if a chaser
@export var chase_accel := 4.0
##Only used if a chaser
@export var chase_limit := 200.0
##Only used if a chaser
@export var target : Player

var ignorey := false

var dirx := 0
var diry := 0

func _ready():
	if get_parent() is Level:
		level = get_parent()
	if level == null and owner is Level:
		level = owner
	if target == null && get_parent() != null:
		for i in get_parent().get_children():
			if i is Player:
				target = i
	graphic.rotation_degrees = rotate
	graphic.modulate = level.level_shade
	if dirx != 0:
		direction.x = dirx
	if diry != 0:
		direction.y = diry
	if !chaser:
		velocity = speed * direction.normalized()
	if Master.isWoke:
		var pronoun = Label.new()
		pronoun.position.y = -36
		pronoun.size.x = 128
		pronoun.position.x = -64
		pronoun.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var th = Theme.new()
		pronoun.add_theme_font_override(&"font", load("uid://bb152qtgi78wm"))
		pronoun.add_theme_constant_override(&"outline_size", 7)
		pronoun.theme = th
		pronoun.text = ["They","He","She","It"].pick_random() + "/" + ["Them","Him","Her","Its"].pick_random()
		if randi_range(0,10) == 10:
			pronoun.text = "Any"
		if randi_range(0,10) == 10:
			pronoun.text = "Ask!"
		add_child(pronoun)


func _physics_process(delta):
	if get_parent() is Level and level == null:
		level = get_parent()
	if !ignorey:
		if max(abs(global_position.x), abs(global_position.y)) > (level.bounds + DESPAWN_RADIUS) * level.scale.x:
			on_death.emit()
			queue_free()
	else:
		if max(abs(global_position.x), abs(level.bounds/2)) > (level.bounds + DESPAWN_RADIUS) * level.scale.x:
			on_death.emit()
			queue_free()
	if chaser and !dead:
		if target != null:
			direction = (target.global_position - global_position).normalized()
		velocity += direction * chase_accel
		velocity = velocity.limit_length(chase_limit)
	
	var collision_info = move_and_collide(velocity * delta * scale)
	if collision_info:
		velocity = velocity.bounce(collision_info.get_normal())

func death():
	dead = true
	on_death.emit()
	if do_thought != "":
		pass
	graphic.visible = false
	velocity = Vector2.ZERO
	collision.disabled = true
	death_sound.pitch_scale = randf_range(death_sound_pitch.x, death_sound_pitch.y)
	death_sound.play()
	if horn_sound != null:
		horn_sound.play()
	popup.scoreText.text = str(score_value)
	level.level_bonus += score_value
	popup.popup()
	
