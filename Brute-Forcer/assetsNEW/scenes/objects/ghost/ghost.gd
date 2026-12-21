extends CharacterBody2D
class_name Ghost

@export var target : Player
var level : Level

@onready var sprite := $Sprite2D as Sprite2D
@onready var offscreen_indicator := $OffscreenIndicator as Node2D
@onready var offscreen_arrow := $OffscreenIndicator/Arrow as Node2D
@onready var offscreen_sprite := $OffscreenIndicator/Sprite as Sprite2D
@onready var graze_particles: GPUParticles2D = %GrazeParticles
@onready var graze_sound: AudioStreamPlayer = %GrazeSound

const ACCEL_NORMAL = 0.35
const LIMIT_NORMAL = 40.0
const ACCEL_HARD = 2.0
const LIMIT_HARD = 150.0

const AFTERIMAGE_THRESHOLD_MIN := 20.0
const AFTERIMAGE_THRESHOLD_MAX := 150.0
const AFTERIMAGE_OPACITY := 0.75
const AFTERIMAGE_FADE_TIME := 0.2
const AFTERIMAGE_RATE := 0.05

var acceleration := ACCEL_NORMAL
var speed_limit := LIMIT_NORMAL
var direction := Vector2.ZERO

var parry_stun := 0
var stored_velocity : Vector2

var afterimage_cooldown := 0.0

signal caught

# lower, upper
const OFFSCREEN_SWEET_SPOT := Vector2(20, 120)
const OFFSCREEN_SCALE := Vector2(0.25, 0.75)
## Tweaks the scaling curve of the offscreen indicator, although it's funky.
## Specifically, sets the low end of the lerp.
const OFFSCREEN_SCALE_TWEAK := -0.4

func _ready():
	sprite.texture = Master.ghost_costume.graphic
	sprite.material = Master.ghost_costume.material
	offscreen_sprite.texture = sprite.texture
	offscreen_sprite.material = sprite.material
	graze_particles.texture = sprite.texture
	graze_particles.material = sprite.material
	%GrazeSound.stream = Master.ghost_costume.sound
	if level == null and (owner is Level):
		level = owner
	if get_parent() is Level and level == null:
		level = get_parent()
	if !is_in_group("editorLevel"):
		if level.mode == Level.MODES.NORMAL and !level.test_mode and level.mod_data.mods["easy_mode"]:
			queue_free()
			return
		if (level.mode == Level.MODES.NORMAL or level.mode == Level.MODES.ENDLESS) and !level.test_mode and level.mod_data.mods["hard_mode"]:
			acceleration = ACCEL_HARD
			speed_limit = LIMIT_HARD
	caught.connect(level.death)
	sprite.modulate = level.level_shade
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
	if is_in_group("editorLevel"):
		if target == null:
			for i in get_parent().get_children():
				if i is Player:
					target = i
	if target != null:
		direction = (target.global_position - global_position).normalized()
	if parry_stun <= 0:
		velocity += direction * acceleration
		velocity = velocity.limit_length(speed_limit)
	else:
		parry_stun -= 1
		if parry_stun <= 0:
			velocity = stored_velocity
	
	move_and_slide()
	#var collision_info = move_and_collide(velocity * delta * scale)
	#if collision_info:
		#velocity = velocity.bounce(collision_info.get_normal())
	
	# check to see if offscreen, within sweet spot
	var too_close := level.bounds + OFFSCREEN_SWEET_SPOT.x
	var too_far := level.bounds + OFFSCREEN_SWEET_SPOT.y
	var rel_pos := global_position - level.camera.get_screen_center_position() - Vector2(128.0, 0.0) / level.camera.zoom
	var is_offscreen_x := absf(rel_pos.x) > too_close and absf(rel_pos.x) < too_far
	var is_offscreen_y := absf(rel_pos.y) > too_close and absf(rel_pos.y) < too_far
	if offscreen_indicator == null: #TEMPORARY
		return
	offscreen_indicator.visible = is_offscreen_x or is_offscreen_y
	if offscreen_indicator.visible:
		var ind_level_pos := Vector2.ZERO
		# position the indicator correctly
		if is_offscreen_x and is_offscreen_y:
			ind_level_pos.x = signf(rel_pos.x) * (level.bounds - 16)
			ind_level_pos.y = signf(rel_pos.y) * (level.bounds - 16)
		elif is_offscreen_x:
			ind_level_pos.x = signf(rel_pos.x) * (level.bounds - 16)
			ind_level_pos.y = ind_level_pos.x * (rel_pos.y / rel_pos.x)
		elif is_offscreen_y:
			ind_level_pos.y = signf(rel_pos.y) * (level.bounds - 16)
			ind_level_pos.x = ind_level_pos.y * (rel_pos.x / rel_pos.y)
		
		offscreen_indicator.position = ind_level_pos - rel_pos
		offscreen_sprite.scale = sprite.scale * maxf(OFFSCREEN_SCALE.x, 
			lerpf(OFFSCREEN_SCALE_TWEAK, OFFSCREEN_SCALE.y, ind_level_pos.length_squared() / rel_pos.length_squared()))
		offscreen_arrow.rotation = offscreen_indicator.position.angle() + PI
	
	# graze stuff :P
	var graze_target := target
	if not target:
		graze_target = level.player
	graze_particles.look_at(graze_target.global_position)
	
	## afterimages
	#if target and target.mod_active("hard_mode"):
		#afterimage_cooldown -= delta
		#if velocity.is_zero_approx():
			#afterimage_cooldown = 0.0
		#if afterimage_cooldown <= 0.0:
			#afterimage_cooldown += AFTERIMAGE_RATE
			#if velocity.length() >= AFTERIMAGE_THRESHOLD_MIN:
				#var afterimage = Sprite2D.new()
				#afterimage.texture = sprite.texture
				#afterimage.global_position = sprite.global_position
				#afterimage.scale = sprite.scale
				#afterimage.z_index = -1
				#var weight = inverse_lerp(AFTERIMAGE_THRESHOLD_MIN, AFTERIMAGE_THRESHOLD_MAX, velocity.length())
				#afterimage.modulate.a = lerpf(0.0, AFTERIMAGE_OPACITY, weight)
				#var tween = afterimage.create_tween()
				#tween.tween_property(afterimage, ^"modulate:a", 0.0, lerpf(0.0, AFTERIMAGE_FADE_TIME, weight))
				#tween.tween_callback(afterimage.queue_free)
				#$AfterImages.add_child(afterimage)


func _on_hitbox_body_entered(body: Node2D):
	if body is Player:
		if body.parry_active > body.PARRY_WINDOW:
			parry_stun = body.PARRY_TIME
			stored_velocity = velocity
			velocity = Vector2.ZERO
			body.transition_to("PParry")
		else:
			caught.emit(Level.DEATH_TYPES.NORMAL, self)

func _on_graze_detector_body_entered(body: Node2D) -> void:
	graze_particles.emitting = true


func _on_graze_detector_body_exited(body: Node2D) -> void:
	graze_particles.emitting = false
	#graze_sound.play()
