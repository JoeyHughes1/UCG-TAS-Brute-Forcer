class_name RobertCutscene
extends Node2D


# The Sequence:
# - player enters room
#   - fade entrance closed/darkened over *
# - all dialogue lines play out *
# - exit mechanism appears
# - piano recital starts *
#   - basement music fades out
#   - piano playing animation starts *
#   - piano music starts *
# - stand and bow animation plays *


signal cutscene_started()
signal dialogue_ended()


@export var dialogue_prefix : String
@export var dialogue_count : int
@export var dialogue_pause : float

@export_group("External References")
@export var credits : Credits
@export var entrance_tiles : TileMapLayer
@export var entrance_darkness : Node2D
@export var player_detector : Area2D
@export var exit_detector : Area2D

@export_group("Internal References")
@export var _robert: AnimatedSprite2D
@export var _recital: AudioStreamPlayer
@export var _walk_destination: Node2D


func _ready() -> void:
	if Master.save_data.QUEST_PROGRESS >= 5:
		queue_free()

func play_cutscene() -> void:
	print("fun")
	await close_room()
	_robert.play(&"turn")
	await _robert.animation_finished
	await show_dialogues()
	await open_exit()
	await play_piano()


func close_room() -> void:
	var tween := create_tween()
	for i : CollisionShape2D in player_detector.get_children():
		i.set_deferred(&"disabled", true)
	entrance_tiles.enabled = true
	entrance_tiles.modulate.a = 0.0
	entrance_darkness.modulate.a = 0.0
	entrance_darkness.show()
	tween.set_parallel(true)
	tween.tween_property(entrance_tiles, ^"modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(entrance_darkness, ^"modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(credits._basement_music, ^"volume_linear", 0.0, 1.0)
	await tween.finished


func show_dialogues() -> void:
	for i in dialogue_count:
		var key := dialogue_prefix + str(i + 1)
		_robert.play(&"talk")
		await credits.show_dialog(key, null)
		_robert.play(&"wait")
		await create_tween().tween_interval(dialogue_pause).finished
	credits._dialog_label.text = ""


func open_exit() -> void:
	Master.current.award_unlock(&"costume_nothing")
	Master.save_data.QUEST_PROGRESS = 5
	Master.save_data.write_save()


func play_piano() -> void:
	for i : CollisionShape2D in exit_detector.get_children():
		i.set_deferred(&"disabled", true)
	_robert.play(&"play")
	_recital.play()
	await _recital.finished
	_robert.play(&"bow")
	await _robert.animation_finished
	_robert.play(&"turn_back")
	await _robert.animation_finished
	_robert.play(&"walk")
	create_tween().tween_property(_robert, ^"global_position", _walk_destination.global_position, 10.0)
