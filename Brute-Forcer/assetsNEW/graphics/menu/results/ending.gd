extends GameScene
var speedAdd = 0

const MUSIC_OFFSET := 0.5
const MAX_DESYNC := 0.1
const CUTSCENE_ID := &"Ending"

func _ready():
	$TheOthers.texture = Master.costume.graphic
	#$TheOthers.material = Master.costume.material
	$PlayerFirst.texture = Master.costume.graphic
	$PlayerFirst.material = Master.costume.material
	$PlayerSecond.texture = Master.costume.graphic
	$PlayerSecond.material = Master.costume.material
	$RUncanny.texture = Master.ghost_costume.graphic
	$RUncanny.material = Master.ghost_costume.material
	$Jumpscare.texture = Master.ghost_costume.graphic
	$Jumpscare.material = Master.ghost_costume.material
	$SCARY.stream = Master.ghost_costume.sound
	
	RenderingServer.set_default_clear_color(Color.BLACK)
	if Master.save_data.seen_cutscenes.has(CUTSCENE_ID):
		$SkipAlert.modulate.a = 0.0
		$SkipAlert.show()
		var tween := create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property($SkipAlert, ^"modulate:a", 1.0, 1.0)
		tween.tween_property($SkipAlert, ^"modulate:a", 0.0, 1.0)
	else:
		Master.save_data.seen_cutscenes.append(CUTSCENE_ID)
	Master.save_data.write_save()

func _process(delta: float) -> void:
	var music_time = $Music.get_playback_position()
	var anim_time = $CreditsAnim.current_animation_position
	if $Music.playing and absf(music_time + MUSIC_OFFSET - anim_time) > MAX_DESYNC:
		$CreditsAnim.seek(music_time + MUSIC_OFFSET)
	if Input.is_action_pressed(&"RightClick"):
		$Skipping__.show()
		$SkipAlert.hide()
		$Music.pitch_scale = 4
		$Music.volume_linear = 0.5
		$CreditsAnim.speed_scale = 4
		$Bg/GPUParticles2D.speed_scale = 4
		$InitialBG/snowMist.speed_scale = 0.4
		$snowMist2.speed_scale = 4
		$cloudBurst.speed_scale = 4
		$TheOthers.speed_scale = 4
	else:
		speedAdd = 0
		$Skipping__.hide()
		$Music.pitch_scale = 1
		$Music.volume_linear = 1.0
		$CreditsAnim.speed_scale = 1
		$Bg/GPUParticles2D.speed_scale = 1
		$InitialBG/snowMist.speed_scale = 0.1
		$snowMist2.speed_scale = 1.0
		$cloudBurst.speed_scale = 1
		$TheOthers.speed_scale = 1
		# lovely!
	
	if Input.is_action_pressed(&"Pause"):
		switch.emit(Master.GameScenes.PTHRU_MENU)

func _on_credits_anim_animation_finished(anim_name: StringName) -> void:
	switch.emit(Master.GameScenes.PTHRU_MENU)
