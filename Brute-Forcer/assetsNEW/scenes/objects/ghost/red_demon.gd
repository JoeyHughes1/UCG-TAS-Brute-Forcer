extends CharacterBody2D
class_name RedDemon

var endless : Endless
var target : Player
var level : Level
var intro := false
@onready var sprite := $Sprite2D as Sprite2D
@onready var hitbox := $Hitbox as Area2D
@onready var hitbox_collision := $Hitbox/CollisionShape2D as CollisionShape2D

@export var afterimageScript : Script

@export var radical := false
@export var speed = 0
var direction := Vector2.ZERO
var cooldown = 0:
	set(new_value):
		if new_value <= 0:
			hitbox_collision.set_deferred(&"disabled", false)
		cooldown = new_value

func _ready():
	if level == null and (owner is Level):
		level = owner
	if get_parent() is Level and level == null:
		level = get_parent()
	if intro:
		$appear.play()
		process_mode = Node.PROCESS_MODE_ALWAYS
		sprite.modulate.a = 0.0
		get_tree().paused = true
		var ogSpeed = speed 
		var ogZoom = level.camera.zoom
		var ogPos = level.camera.position
		var ogOffset = level.camera.offset
		speed = 0
		for i in 100:
			level.camera.zoom = lerp(level.camera.zoom,Vector2(3.5,3.5),0.1)
			level.camera.position = lerp(level.camera.global_position,sprite.global_position - Vector2(32,0),0.1)
			level.camera.offset = lerp(level.camera.offset,Vector2.ZERO,0.1)
			sprite.modulate.a += 0.01
			await get_tree().create_timer(0.01).timeout
		await get_tree().create_timer(0.15).timeout
		$appear.stop()
		endless.play_music.emit(Master.Music.RADICAL_DEMON if radical else Master.Music.ENDLESS_DEMON)
		process_mode = Node.PROCESS_MODE_INHERIT
		speed = ogSpeed
		get_tree().paused = false
		for i in 100:
			level.camera.zoom = lerp(level.camera.zoom,ogZoom,0.1)
			level.camera.position = lerp(level.camera.position,ogPos,0.1)
			level.camera.offset = lerp(level.camera.offset,ogOffset,0.1)
			await get_tree().create_timer(0.005).timeout

func afterimages():
	var afterimage = sprite.duplicate()
	afterimage.set_script(afterimageScript)
	afterimage.global_position = sprite.global_position
	afterimage.shaky = true
	level.add_child.call_deferred(afterimage)
	afterimage.z_index = 1

func _physics_process(delta):
	afterimages()
	
	if target != null:
		direction = (target.global_position - global_position).normalized()
	velocity = global_position.direction_to(target.global_position) * speed
	
	move_and_slide()
	
	if cooldown > 0:
		cooldown -= 1

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		endless.total_time -= 5.0
		(endless.caught_rad_handed if radical else endless.demon_caught).play()
		endless.demon_jumpscare.play(&"radscare" if radical else &"jumpscare")
		hitbox_collision.set_deferred(&"disabled", true)
		cooldown = 60
