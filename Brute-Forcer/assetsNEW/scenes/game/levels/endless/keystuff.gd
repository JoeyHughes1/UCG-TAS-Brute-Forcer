extends Node2D

@export var key_id : StringName

@onready var crusher1: Area2D = $convinientcrusher
@onready var crusher2: Area2D = $inconvinientcrusher
@onready var nocheating: Area2D = $nocheating
@onready var timer: Timer = $Timer

@onready var level: Level = $".."
var seq_started := false
var siner = 0
var death := false
var cheated := false
var keys := 0
func _ready():
	if level.get_parent() is Endless:
		level.get_parent().timer_is_going = true
	if Master.save_data.QUEST_PROGRESS < 2 or Master.save_data.quest_keys[key_id]:
		queue_free()
		return
	show()

var seq2_started := false

func awardKey():
	Master.save_data.quest_keys[key_id] = true
	Master.save_data.write_save()
	Master.current.secret_key_anim.play(&"Anim")
	queue_free()

func fakeAwardKey():
	Master.current.secret_key_anim.play(&"Anim")

@onready var crush: AudioStreamPlayer = $crush


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		if body.velocity.x > 0 && !seq_started:
			startSeq(body)


func _physics_process(delta: float) -> void:
	siner += 1
	$thekeyitself/Sprite2D.scale.x = lerp($thekeyitself/Sprite2D.scale.x,1.0,0.2)
	$thekeyitself/Sprite2D.scale.y = lerp($thekeyitself/Sprite2D.scale.y,1.0,0.2)
	if cheated && $thekeyitself/Sprite2D.modulate.a > 0.0:
		$thekeyitself/Sprite2D.modulate.a -= 0.05
	$thekeyitself/Sprite2D.rotation_degrees = cos(siner * 0.05) * 16
	if Input.is_action_just_pressed("Teleport") && seq_started:
		startSeq4(level.player)
		cheated = true


func startSeq(body):
	if level.get_parent() is Endless:
		level.get_parent().timer_is_going = false
	if death:
		return
	seq_started = true
	var tween = create_tween()
	tween.tween_property(crusher1,"position",Vector2(crusher1.position.x,body.position.y + 32),0.3)
	await tween.finished
	crush.volume_db = 0
	crush.play()
	timer.wait_time = 0.7
	timer.start()
	await timer.timeout
	if body.position.x < 136:
		startSeq2(body)
	timer.wait_time = 1
	timer.start()
	await timer.timeout
	tween = create_tween()
	tween.tween_property(crusher1,"position",Vector2(crusher1.position.x,-360),1)
	timer.wait_time = 0.5
	timer.start()
	await timer.timeout
	if !seq2_started:
		startSeq3(body)
	timer.wait_time = 1.0
	timer.start()
	await timer.timeout
	if !death:
		$keyappear.play()
		$thekeyitself.position = Vector2(-232,224)
		$thekeyitself/Sprite2D.scale *= 6


func startSeq3(body):
	if death:
		return
	crusher2.position.x = body.position.x
	crusher2.position.y = 640
	var tween = create_tween()
	tween.tween_property(crusher2,"position",Vector2(crusher2.position.x,-360),0.9)


func startSeq4(body):
	if death:
		return
	if nocheating == null:
		return
	var tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(nocheating,"position",Vector2(body.position.x,nocheating.position.y),0.05)


func startSeq5(body):
	if death:
		return
	if nocheating == null:
		return
	var tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(nocheating,"position",Vector2(440,nocheating.position.y),9)

func startSeq2(body):
	if death:
		return
	seq2_started = true
	crusher2.position.x = body.position.x
	var tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	var tim = 0.2
	if keys == 1:
		tim = 0.8
	tween.tween_property(crusher2,"position",Vector2(crusher2.position.x,body.position.y + 200),tim)
	await tween.finished
	crush.volume_db = 5
	crush.play()
	if keys == 1:
		Master.current.secret_key_anim.play(&"fake")
	timer.wait_time = 0.5
	timer.start()
	await timer.timeout
	tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(crusher2,"position",Vector2(crusher2.position.x,-360),1)

@onready var dead: AudioStreamPlayer = $dead
@onready var blood: GPUParticles2D = $bloodBits

func handleKill(body):
	if body is Player:
		if keys == 1:
			Master.current.secret_key_anim.play(&"fake")
		death = true
		var b = blood.duplicate()
		add_child(b)
		b.global_position = body.global_position
		b.emitting = true
		dead.volume_db = 5
		dead.play()
		level.death(Level.DEATH_TYPES.WALL_STUCK)
		if level.get_parent() is Endless:
			level.get_parent().play_music.emit(Master.Music.NONE)
		$gameover.show()
		$iwbtg.play()
	if body is Ghost:
		var b = blood.duplicate()
		add_child(b)
		b.global_position = body.global_position
		b.emitting = true
		dead.volume_db = 0
		dead.play()
		body.queue_free()
	if body is RedDemon:
		var b = blood.duplicate()
		add_child(b)
		b.global_position = body.global_position
		b.emitting = true
		dead.volume_db = 0
		dead.play()
		body.queue_free()
func _on_convinientcrusher_body_entered(body: Node2D) -> void:
	handleKill(body)


func _on_inconvinientcrusher_body_entered(body: Node2D) -> void:
	handleKill(body)


func _on_thekeyitself_body_entered(body: Node2D) -> void:
	if cheated:
		return
	if body is Player:
		if keys == 0:
			$keyfakeout.play()
			$thekeyitself/Sprite2D.scale *= 6
			$thekeyitself.position = Vector2(112,96)
			keys = 1
			startSeq5(body)
			return
		if keys == 1:
			nocheating.queue_free()
			fakeAwardKey()
			cheated = true ## not really cheating but this hides the key so its whatever
			timer.wait_time = 1.5
			timer.start()
			await timer.timeout
			startSeq2(body)
			timer.wait_time = 2.5
			timer.start()
			await timer.timeout
			if !death:
				if level.get_parent() is Endless:
					level.get_parent().timer_is_going = true
				awardKey()
