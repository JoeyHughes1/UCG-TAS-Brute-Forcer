extends EditorRunnable
class_name EditorSand
var level : Level
var points = []
@onready var polygon: Polygon2D = $Polygon2D
var deco = 0
static var player_claimer: Node = null
func _ready():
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



func _exit_tree() -> void:
	if player_claimer == self:
		player_claimer = null

func _physics_process(delta):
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
	for body in get_overlapping_bodies():
		if body is Player and (player_claimer == self or player_claimer == null):
			player_claimer = self
			body.velocity = lerp(body.velocity, Vector2.ZERO, 0.15)
		elif body is Baddie:
			pass

func _on_body_entered(body: Node2D) -> void:
	if body is Player and player_claimer == null:
		player_claimer = self

func _on_body_exited(body: Node2D) -> void:
	if player_claimer == self:
		player_claimer = null

func set_polygon(poly):
	polygon.polygon = poly
	var a = 0
	for i in points:
		i.position = poly[a]
		a += 1
