extends Area2D
class_name Portal

@export var graphic : AnimatedSprite2D
@export var collision : CollisionShape2D
var inactive := false
@export var portal_target : Portal

@export var level : Level

func _ready():
	if level == null and owner is Level:
		level = owner
	if get_parent() is Level and level == null:
		level = get_parent()
	if portal_target != null:
		body_entered.connect(teleport)
	else:
		graphic.self_modulate = Color.from_hsv(0, 0, 0.5, 1)
	if inactive:
		graphic.self_modulate = Color.from_hsv(0, 0, 0.5, 1)
		portal_target = null

func _physics_process(delta: float) -> void:
	if get_parent() != null && is_in_group("editorLevel") && portal_target == null && inactive == false:
		for i in get_parent().get_children():
			if i is Portal && i != self && i.modulate == modulate:
				body_entered.connect(teleport)
				portal_target = i
				graphic.self_modulate = Color.from_hsv(0, 0, 1, 1)
	if portal_target != null:
		graphic.rotation += 0.1

func teleport(body : Node2D):
	if body is Player:
		var p := body as Player
		if !p.portal_sick and portal_target != null:
			p.portal_sick_timer = 2
			p.portal_sick = true
			p.global_position = portal_target.global_position
			$sfxPortal.play()
