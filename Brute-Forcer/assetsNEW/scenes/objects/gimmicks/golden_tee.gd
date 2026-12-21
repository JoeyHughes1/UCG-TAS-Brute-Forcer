extends Area2D


signal landed()


@export var level: Level

@export_group("Animation Control")
@export var _animation_ratio: float = 0.0
@export var _player_velocity := Vector2.ZERO

@export_group("Internal References")
@export var _anims: AnimationPlayer
@export var _fake_player: Sprite2D
@export var _animated_pos: Marker2D
@export var _music: AudioStreamPlayer
@export var _skipping: Label


var _player_pos := Vector2.ZERO
var _dropped_in := false
var _anim_started := false


func drop_in() -> void:
	if _dropped_in: return
	_dropped_in = true
	var tween = create_tween()
	tween.tween_property(self, ^"position", Vector2.ZERO, 0.5)
	tween.tween_property(self, ^"monitoring", true, 0.0)
	tween.tween_callback($sfxLand.play)
	tween.tween_callback(landed.emit)


func _enter_tree() -> void:
	if not level:
		level = owner as Level


func _physics_process(delta: float) -> void:
	_player_pos += _player_velocity * delta
	_fake_player.global_position = _player_pos.lerp(_animated_pos.global_position, _animation_ratio)
	
	if _anim_started and Input.is_action_pressed(&"RightClick"):
		_anims.speed_scale = 4.0
		_music.pitch_scale = 4.0
		_music.volume_linear = 0.5
		_skipping.show()
	else:
		_anims.speed_scale = 1.0
		_music.pitch_scale = 1.0
		_music.volume_linear = 1.0
		_skipping.hide()


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player:
		PThru.current.play_music.emit(Master.Music.NONE)
		_player_pos = player.global_position
		_player_velocity = player.velocity
		_fake_player.global_position = player.global_position
		_fake_player.texture = player.sprite.texture
		_fake_player.visible = true
		player.visible = false
		player.transition_to("PCustom")
		_anims.play(&"attract")
		_anim_started = true


func _win_level() -> void:
	RenderingServer.set_default_clear_color(Color.WHITE)
	level.progress.emit(Endless.LEVEL_TRANSITION.NORMAL)


func _on_progress(trans_mode : PThru.LEVEL_TRANSITION) -> void:
	if trans_mode == PThru.LEVEL_TRANSITION.GOLDEN_TEE:
		Master.game_data.current_pthru.can_swim = true
		drop_in()
