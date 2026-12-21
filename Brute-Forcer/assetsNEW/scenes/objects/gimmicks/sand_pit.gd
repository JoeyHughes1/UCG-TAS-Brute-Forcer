extends Area2D

var level : Level

static var player_claimer: Node = null

func _ready():
	$CollisionPolygon2D.polygon = $Polygon2D.polygon
	if level == null and owner is Level:
		level = owner

func _exit_tree() -> void:
	if player_claimer == self:
		player_claimer = null

func _physics_process(delta):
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
