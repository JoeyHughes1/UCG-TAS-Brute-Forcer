extends EditorRunnable
class_name EditorWater
var points = []
const RIPPLE_INTERVAL := 0.1
const RIPPLE_SCALE_MIN := 0.0
const RIPPLE_SCALE_MAX := 0.5
var deco = 0
@onready var polygon: Polygon2D = $Polygon2D
var level : Level
var pthru_data : PthruData


@export var always_kill = true

var player : Player
var make_ripples := false
var ripple_countdown := RIPPLE_INTERVAL


func _ready() -> void:
	pthru_data = Master.game_data.current_pthru
	if get_parent() is Level and level == null:
		level = get_parent()
	if level == null and owner is Level:
		level = owner
	var a = 0
	for i in $Polygon2D.polygon:
		var p = $points/point1.duplicate()
		$points.add_child(p,true)
		points.append(p)
		p.position = i
		a += 1
	$points/point1.queue_free()
	$CollisionPolygon2D.polygon = $Polygon2D.polygon
	if !is_in_group("editorObject"):
		$points.queue_free()


func _physics_process(delta: float) -> void:
	if get_parent() is Level and level == null:
		level = get_parent()
	var a = 0
	if is_in_group("editorObject"):
		for i in points:
			if i == null:
				queue_free()
				return
			$Polygon2D.polygon[a] = i.position
			a += 1
	$CollisionPolygon2D.polygon = $Polygon2D.polygon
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

func set_polygon(poly):
	polygon.polygon = poly
	var a = 0
	for i in points:
		i.position = poly[a]
		a += 1
