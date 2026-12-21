extends Sprite2D
class_name MinimapBlip

static var self_scene = preload("uid://1cm1x55t7cn3")

var minimap : Node2D
var map_radius : float
var bounds : float
var target : Node2D

static func initialize(mm : Node2D, mr : float, b : float, t : Node2D) -> MinimapBlip:
	var blip := self_scene.instantiate() as MinimapBlip
	blip.minimap = mm
	blip.map_radius = mr
	blip.bounds = b
	blip.target = t
	return blip

func _physics_process(delta: float) -> void:
	position = target.global_position / bounds * map_radius
	if target is EnemyGolfer:
		if target.state == EnemyGolfer.States.DEAD:
			self_modulate = Color.TRANSPARENT
			$Skull.visible = true
		else:
			self_modulate = Color.BLUE
			$Skull.visible = false
