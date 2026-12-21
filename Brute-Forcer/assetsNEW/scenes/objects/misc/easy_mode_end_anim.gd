extends CanvasLayer

const MUSIC_OFFSET := 0.5
const MAX_DESYNC := 0.1
const CUTSCENE_ID := &"EndingEasy"

@onready var anim := $AnimationPlayer as AnimationPlayer

@export var level : Level

func _physics_process(delta: float) -> void:
	if !anim.current_animation.is_empty():
		#var music_time = $Music.get_playback_position()
		#var anim_time = anim.current_animation_position
		#if $Music.playing and absf(music_time + MUSIC_OFFSET - anim_time) > MAX_DESYNC:
			#anim.seek(music_time + MUSIC_OFFSET)
		if Input.is_action_pressed(&"RightClick"):
			$Skipping__.show()
			$SkipAlert.hide()
			$Music.pitch_scale = 4
			$Music.volume_linear = 0.5
			anim.speed_scale = 4
		else:
			$Skipping__.hide()
			$Music.pitch_scale = 1
			$Music.volume_linear = 1.0
			anim.speed_scale = 1
			
		if Input.is_action_pressed(&"Pause"):
			level.get_parent().switch.emit(Master.GameScenes.PTHRU_MENU)

func cutscene_play():
	print("hello")
	if Master.save_data.seen_cutscenes.has(CUTSCENE_ID):
		$SkipAlert.modulate.a = 0.0
		$SkipAlert.show()
		var tween := create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property($SkipAlert, ^"modulate:a", 1.0, 1.0)
		tween.tween_property($SkipAlert, ^"modulate:a", 0.0, 1.0)
	else:
		Master.save_data.seen_cutscenes.append(CUTSCENE_ID)
	Master.save_data.write_save()
	anim.play(&"Anim")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	level.get_parent().switch.emit(Master.GameScenes.PTHRU_MENU)
