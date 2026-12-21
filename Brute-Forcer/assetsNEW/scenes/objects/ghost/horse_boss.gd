extends CharacterBody2D
class_name HorseBoss

signal died_for_good()

enum BOSS_MODES {
	NORMAL,
	LOSS,
	WIN,
	DEFEAT
}

@onready var horseboom := preload("res://assetsNEW/scenes/objects/deco/horse_explosion_fx.tscn") 
var visualstimer := 0

@export var health := 10:
	set(new_value):
		health = new_value
		if meter != null:
			meter.set_health(new_value)


@export var target : Player
@export var level : BossLevel
@export var meter : HorseMeter

@export var direction := Vector2.ZERO
@export var BASE_SPEED : float
@export var attack_time : int = 0

## How many frames before charging the horse picks his target.
@export var target_delay : int = 0
var targetted := false

@export var afterimageScript : Script
@export var send_afterimage_to : Node2D

## Whether the final death animation should happen at zero health
@export var end_of_life: bool = false
@export var darkness_to_convert : CanvasModulate

## Pitch that music should be at by the time boss health is depleted.
@export var end_music_pitch: float = 1.0


@onready var sprite := $Sprite2D as Sprite2D
@onready var hitbox := $CollisionShape2D as CollisionShape2D
@onready var sfx_charge_up := $sfxChargeUp as AudioStreamPlayer
@onready var sfx_charge := $sfxCharge as AudioStreamPlayer
@onready var hurt_sfxs := $HurtSounds as Node
@onready var sfx_bounce: AudioStreamPlayer = $sfxBounce
@onready var start_health: int = health

const CHARGE_TIME := 60
var attack_timer := 0

@export var shaker := 0.0

var mode : BOSS_MODES = BOSS_MODES.NORMAL

static var defaultcamerazoom : Vector2

signal caught

func _ready():
	if level == null and owner is Level:
		level = owner
	if meter != null:
		meter.health_bar.max_value = health
		meter.health_bar.value = health
		meter.make_ticks()
	defaultcamerazoom = Vector2(256.0 / level.bounds, 256.0 /  level.bounds)
	caught.connect(level.death)
	sprite.modulate = level.level_shade
	
	#ATTACKS SHOULD BE SPACED OUT FOR AT LEAST 2 SECONDS!
	# I removed restriction it cuz its funny and doesn't break anything - bibizu
	if attack_time >= CHARGE_TIME * 2.0:
		attack_timer = attack_time
	else:
		attack_timer = attack_time
		#assert(false, "Bad horse attack set. Please make it 2 seconds or above.")
	
	velocity = BASE_SPEED * direction.normalized()
	
	#if meter != null:
		#meter.health_bar.set_deferred(&"max_value", health)
		#meter.health_bar.set_deferred(&"value", health)
	if Master.isWoke:
		var pronoun = Label.new()
		pronoun.position.y = -64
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


func _process(delta: float) -> void:
	# alter music pitch
	if end_music_pitch != 1.0 and PThru.current and mode != BOSS_MODES.DEFEAT:
		var music_pitch = lerpf(end_music_pitch, 1.0, float(health) / float(start_health))
		if PThru.current.master.current_song:
			PThru.current.master.current_song.pitch_scale = music_pitch


func constantVisuals():
	visualstimer += 1
	if mode == BOSS_MODES.WIN && visualstimer % 8 == 0:
		shaker += 250
		#var boom = horseboom.instantiate()
		#boom.position = position + Vector2(randf_range(-94,94),randf_range(-94,94))
		#boom.quiet = true
		#level.add_child(boom)
	#var per = 8
	#if attack_timer < CHARGE_TIME && mode == BOSS_MODES.NORMAL:
		#per = 1
	#if visualstimer % per == 0:
		#var afterimage = sprite.duplicate()
		#afterimage.set_script(afterimageScript)
		#afterimage.global_position = global_position + sprite.position
		#if (attack_timer < CHARGE_TIME && mode == BOSS_MODES.NORMAL) || mode == BOSS_MODES.WIN:
			#afterimage.shaky = true
		#if send_afterimage_to != null:
			#send_afterimage_to.add_child.call_deferred(afterimage)
		#else:
			#afterimage.z_index = -1
			#level.add_child.call_deferred(afterimage)
	sprite.offset = Vector2(randf_range(-shaker/10,shaker/10),randf_range(-shaker/10,shaker/10)) 
	shaker = lerp(shaker,0.0,0.1)
	level.camera.zoom = lerp(level.camera.zoom,defaultcamerazoom,0.2)

func _physics_process(delta: float) -> void:
	constantVisuals() # i dont know where to put these
	match mode:
		BOSS_MODES.NORMAL:
			if attack_timer <= target_delay and not targetted:
				direction = target.global_position - global_position
				targetted = true
			if attack_timer > 0:
				attack_timer -= 1
				if attack_timer < CHARGE_TIME:
					velocity = lerp(velocity, Vector2.ZERO, 0.03)
					sprite.scale.x = lerp(sprite.scale.x, 0.3, 0.03)
					sprite.scale.y = lerp(sprite.scale.y, 0.2, 0.03)
					sprite.self_modulate.s += 0.005
					shaker += 20
				else:
					if velocity.length() > BASE_SPEED:
						velocity = velocity.normalized() * lerp(velocity.length(), BASE_SPEED, 0.03)
					if attack_timer == CHARGE_TIME:
						sfx_charge_up.play()
			else:
				targetted = false
				velocity = BASE_SPEED * 3 * direction.normalized()
				attack_timer = attack_time
				sprite.scale = Vector2(0.25, 0.25)
				sprite.self_modulate.s = 0.0
				sfx_charge.play()
		BOSS_MODES.WIN:
			if Input.is_action_just_pressed("Click"):
				velocity.y = -600.0
			velocity.y -= 2.0
			if global_position.y < -level.bounds - 128:
				level.win()
				queue_free()
		_:
			pass
	
	var collision_info = move_and_collide(velocity * delta * scale)
	if collision_info:
		sfx_bounce.play()
		velocity = velocity.bounce(collision_info.get_normal())

func _on_hitbox_body_entered(body: Node2D) -> void:
	caught.emit(Level.DEATH_TYPES.HORSE, self)

func hit() -> void:
	health -= 1
	hurt_sfxs.get_children().pick_random().play()
	if health == 0:
		level.level_active = false
		for i in level.uncannies.get_children():
			i.queue_free()
		for i in level.boss_goals.get_children():
			i.queue_free()
		level.player.hitbox.set_deferred(&"disabled", true)
		level.player.velocity = Vector2.ZERO
		level.player.transition_to("PCustom")
		level.player.hit_dir.visible = false
		velocity = Vector2.ZERO
		hitbox.set_deferred(&"disabled", true)
		sprite.scale = Vector2(0.25, 0.25)
		sprite.self_modulate.s = 0.0
		mode = HorseBoss.BOSS_MODES.WIN
		shaker += 1000
		level.camera.zoom = defaultcamerazoom * 2
		var boom = horseboom.instantiate()
		boom.position = position
		level.add_child(boom)
		if end_of_life:
			die_forever()
		return
	shaker += 450
	level.camera.set_deferred(&"zoom", defaultcamerazoom * 1.2)
	var boom = horseboom.instantiate()
	boom.position = position
	level.add_child(boom)


func die_forever() -> void:
	mode = BOSS_MODES.DEFEAT
	modulate = Color(1, 1, 1, 1)
	var anim: AnimationPlayer = $AnimationPlayer
	anim.play(&"die_forever")
	create_tween().tween_property(PThru.current.master.current_song, ^"pitch_scale", 0.0, 1.0)
	if darkness_to_convert != null:
		create_tween().tween_property(darkness_to_convert, ^"color", Color.WHITE, 2.0).set_trans(Tween.TRANS_CUBIC)
	await anim.animation_finished
	level.player.hitbox.set_deferred(&"disabled", false)
	died_for_good.emit()
	queue_free()


func make_boom() -> void:
	var boom = horseboom.instantiate()
	boom.position = position + Vector2(randf_range(-94,94),randf_range(-94,94))
	boom.quiet = true
	level.add_child(boom)
