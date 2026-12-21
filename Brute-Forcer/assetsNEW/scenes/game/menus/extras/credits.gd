class_name Credits
extends Menu


const ROOM_SIZE := Vector2(512.0, 512.0)


@export var characters_per_second: float
@export var room_dialogues : Dictionary[Vector2i, String] = {}

@export_group("Internal References")
@export var _dialog_label: Label
@export var _camera: Camera2D
@export var _player: Player
@export var _lounge_music: AudioStreamPlayer
@export var _basement_music: AudioStreamPlayer
@export var exit_hud : Node2D
@export var exit_bar : TextureProgressBar
@export var _robert_cutscene : RobertCutscene


var text_tween: Tween = null
var current_person : CreditsPerson:
	set(value):
		if current_person != null  and current_person._sprite.animation == &"Talk":
			current_person._sprite.play(&"Idle")
		current_person = value
var current_room := Vector2i.ZERO

var lounge_tween: Tween = null
var basement_tween: Tween = null

const EXITCOUNT := 100
var exitcounter := 0

func _ready() -> void:
	super()
	current_room = Vector2i((_player.position / ROOM_SIZE).floor())
	if current_room in room_dialogues:
		show_dialog(room_dialogues[current_room], null)
	if !Master.save_data.unlocks[&"mod_hard_mode"]:
		$Level/Uncanny.global_position.y = -99999
	if !Master.save_data.unlocks[&"minigame_bartbash"]:
		$Level/ShiverDog.global_position.y = -99999



func _input(event):
	if Input.is_action_pressed(&"Pause"):
		exitcounter += 1
		exit_hud.visible = true
		exit_bar.value = exitcounter
		if exitcounter > EXITCOUNT:
			switch.emit(Master.GameScenes.COSTUME_HOUSE)
	else:
		exitcounter = 0
		exit_hud.visible = false

func _process(delta: float) -> void:
	var last_room = current_room
	current_room = Vector2i((_player.position / ROOM_SIZE).floor())
	_camera.position = Vector2(current_room) * ROOM_SIZE
	
	if current_room != last_room:
		_dialog_label.text = ""
		if room_dialogues.has(current_room):
			await get_tree().create_tween().tween_interval(0.25).finished
			show_dialog(room_dialogues[current_room], null)


func show_dialog(dialog_key : String, person : CreditsPerson) -> void:
	_dialog_label.text = tr(dialog_key)
	current_person = person
	await type_text(person)

func type_text(person : CreditsPerson = null) -> void:
	if person != null:
		if person.shocked == false && person.peace == false: person._sprite.play(&"Talk")
	_dialog_label.visible_characters = 0
	if text_tween:
		text_tween.kill()
	text_tween = create_tween()
	var chars = _dialog_label.text.length()
	text_tween.tween_property(_dialog_label, ^"visible_characters", chars, chars / characters_per_second)
	await text_tween.finished
	if person != null and person._sprite.animation == &"Talk":
		person._sprite.play(&"Idle")

func _on_exit_body_entered(body: Node2D) -> void:
	switch.emit(Master.GameScenes.COSTUME_HOUSE)

func _on_breaker_area_body_entered(body: Node2D) -> void:
	$Level/NTilesLOCK.enabled = false
	%BreakerSpark.play()
	$Level/Basement/TotalDarknessBlock.visible = false
	$Level/FGStuff/BreakerLighting.visible = false
	$Level/Breaker/BreakerArea/CollisionShape2D.set_deferred(&"disabled", true)


func _on_to_basement_body_entered(body: Node2D) -> void:
	if lounge_tween:
		lounge_tween.kill()
	lounge_tween = create_tween()
	lounge_tween.tween_property(_lounge_music, ^"volume_linear", 0.0, 1.0).set_trans(Tween.TRANS_CUBIC)


func _on_from_basement_body_entered(body: Node2D) -> void:
	if lounge_tween:
		lounge_tween.kill()
	lounge_tween = create_tween()
	lounge_tween.tween_property(_lounge_music, ^"volume_linear", 1.0, 1.0).set_trans(Tween.TRANS_CUBIC)

func _on_to_zendo_body_entered(body: Node2D) -> void:
	if lounge_tween:
		lounge_tween.kill()
	lounge_tween = create_tween()
	lounge_tween.tween_property(_lounge_music, ^"volume_linear", 0.0, 1.0).set_trans(Tween.TRANS_CUBIC)


func _on_from_zendo_body_entered(body: Node2D) -> void:
	if lounge_tween:
		lounge_tween.kill()
	lounge_tween = create_tween()
	lounge_tween.tween_property(_lounge_music, ^"volume_linear", 1.0, 1.0).set_trans(Tween.TRANS_CUBIC)

func _on_to_deep_basement_body_entered(body: Node2D) -> void:
	if basement_tween:
		basement_tween.kill()
	basement_tween = create_tween()
	basement_tween.tween_property(_basement_music, ^"volume_linear", 1.0, 1.0).set_trans(Tween.TRANS_CUBIC)


func _on_from_deep_basement_body_entered(body: Node2D) -> void:
	if basement_tween:
		basement_tween.kill()
	basement_tween = create_tween()
	basement_tween.tween_property(_basement_music, ^"volume_linear", 0.0, 1.0).set_trans(Tween.TRANS_CUBIC)


func _on_bobmunculua_dialog_triggered(dialog_key, person):
	pass # Replace with function body.


func _on_animation_player_animation_finished(anim_name):
	get_tree().quit()


func _on_player_detector_body_entered(body):
	if _robert_cutscene:
		_robert_cutscene.play_cutscene()
