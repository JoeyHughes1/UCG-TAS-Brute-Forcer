extends Menu
class_name SoundTest

@export var songs : Array[SoundTestSong]
var song_button := load("uid://qred378pxvy8")
@export var dancer : Dancer

@onready var player := $Music as AudioStreamPlayer
@onready var pause_mix := $PauseMix as CheckButton
@onready var song_name := $Name as Label
@onready var song_description := $Description as Label
@onready var twinkles: CPUParticles2D = $Background/Twinkles
@onready var poker: AnimatedSprite2D = $CD/Poker
@onready var speakers: Node2D = $Background/Speakers

var paused: bool = true
var can_pause: bool = false

var use_pause_mix: bool = false:
	set(value):
		if poker.is_playing():
			return
		use_pause_mix = value
		if use_pause_mix:
			poker.play(&"poke")
			player.pitch_scale = 0.75
			$CD.speed_scale = 0.75
			$PauseMix.visible = true
		else:
			poker.play(&"unpoke")
			player.pitch_scale = 1.0
			$CD.speed_scale = 1.0
			$PauseMix.visible = false

func _ready():
	$PausePlay.position.x = 9001
	play_music.emit(music)
	for i in songs.size():
		var song := songs[i]
		var unlocked = true
		if Master.save_data and not song.required_unlock.is_empty():
			unlocked = Master.save_data.unlocks[song.required_unlock]
		var button : SoundTestButton = song_button.instantiate()
		button.label.text = str(i) + ": " + (song.name if unlocked else "???")
		button.button.visible = unlocked
		button.button.modulate = song.cd_color
		button.button.pressed.connect(play_song.bind(i))
		button_group.add_child(button)
	$PausePlay.texture_normal = load("uid://xqkbgqr0chte")
	$Node2D/dancer.texture = Master.ghost_costume.graphic
	$Node2D/dancer.material = Master.ghost_costume.material

func _physics_process(delta: float) -> void:
	if player.playing:
		var song_stream := player.stream
		if song_stream is AudioStreamSynchronized:
			song_stream = song_stream.get_sync_stream(0)
		var bpm: float = song_stream.get_bpm()
		var bps := bpm / 60.0
		var bars: float = song_stream.get_bar_beats()
		var speaker_speed := bps / bars
		if use_pause_mix:
			speaker_speed *= 0.5
		for s: AnimatedSprite2D in speakers.get_children():
			s.speed_scale = speaker_speed
	else:
		$CD.pause()
		for s: AnimatedSprite2D in speakers.get_children():
			s.stop()
	
	var bus_idx = AudioServer.get_bus_index(&"Analyzer")
	var left = AudioServer.get_bus_peak_volume_left_db(bus_idx, 0)
	var right = AudioServer.get_bus_peak_volume_right_db(bus_idx, 0)
	var volume = (db_to_linear(left) + db_to_linear(right)) * 1.5
	var twinkle_scale = lerpf(twinkles.scale_amount_min, 0.0, delta * 5.0)
	if volume > twinkle_scale:
		twinkle_scale = volume
	twinkles.scale_amount_min = twinkle_scale
	twinkles.scale_amount_max = twinkle_scale * 2.0

func play_song(ID : int):
	if paused:
		$Music.set_stream_paused(false)
		$Node2D/dancer/AnimationPlayer.play("dancing")
		$Node2D/dancer.texture = Master.costume.graphic
		$Node2D/dancer.material = Master.costume.material
		paused = false
	$PausePlay.texture_normal = load("uid://xqkbgqr0chte")
	$PausePlay.position = Vector2(688,384)
	player.stop()
	player.stream = songs[ID].song
	player.play()
	$CD.self_modulate = songs[ID].cd_color
	$CD.play()
	for s: AnimatedSprite2D in speakers.get_children():
		s.stop()
		s.play()
	dancer._ready()
	song_name.text = button_group.get_child(ID).label.text
	song_description.text = tr("SONGDESC_" + songs[ID].desc_key)

func _on_pause_mix_pressed() -> void:
	use_pause_mix = not use_pause_mix


func _on_pause_play_button_down():
	if paused:
		$Music.set_stream_paused(false)
		$CD.play()
		$Node2D/dancer/AnimationPlayer.play("dancing")
		$Node2D/dancer.texture = Master.costume.graphic
		$Node2D/dancer.material = Master.costume.material
		$PausePlayAnim.play("play")
		paused = false
	else:
		$Music.set_stream_paused(true)
		$Node2D/dancer/AnimationPlayer.play("paused")
		$Node2D/dancer.texture = Master.ghost_costume.graphic
		$Node2D/dancer.material = Master.ghost_costume.material
		$PausePlayAnim.play("pause")
		paused = true


func _on_music_finished():
		$Music.set_stream_paused(true)
		$Node2D/dancer/AnimationPlayer.play("paused")
		$Node2D/dancer.texture = Master.ghost_costume.graphic
		$Node2D/dancer.material = Master.ghost_costume.material
		$PausePlayAnim.play("pause")
		paused = true
		$PausePlay.position.x = 9001
