extends Area2D


const RIPPLE_INTERVAL := 0.1
const RIPPLE_SCALE_MIN := 0.0
const RIPPLE_SCALE_MAX := 0.5


var level : Level
var pthru_data : PthruData


@export var always_kill = false

var player : Player
var make_ripples := false
var ripple_countdown := RIPPLE_INTERVAL


func _ready() -> void:
	pthru_data = Master.game_data.current_pthru
	if level == null and owner is Level:
		level = owner


func _physics_process(delta: float) -> void:
	ripple_countdown -= delta
	if ripple_countdown <= 0.0:
		ripple_countdown += RIPPLE_INTERVAL
		if make_ripples:
			var ripple: AnimatedSprite2D = %Ripple.duplicate()
			ripple.animation_finished.connect(ripple.queue_free)
			var weight := inverse_lerp(Player.LAUNCH_PITCH_MIN, Player.LAUNCH_POWER_MAX, player.velocity.length())
			ripple.scale = Vector2.ONE * lerpf(RIPPLE_SCALE_MIN, RIPPLE_SCALE_MAX, weight)
			ripple.global_position = player.global_position
			ripple.modulate.a = 0.35
			add_child(ripple)
			ripple.show()
			ripple.play()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.sfxWaterSplash.play()
		if pthru_data == null or !pthru_data.can_swim or always_kill:
			level.death(Level.DEATH_TYPES.WATER)
			%Splash.global_position = body.global_position
			%Splash.play(&"splash")
		else:
			player = body
			make_ripples = true
			body.goggles.visible = pthru_data.can_swim

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		body.goggles.visible = false
		make_ripples = false
