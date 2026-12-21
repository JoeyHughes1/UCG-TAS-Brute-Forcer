extends Sprite2D
@export var camera : Camera2D
@export var player : Player
var playery = 0
var oldplayery = 0

func _ready() -> void:
	$"../../../Tiles/StuckTiles".show()
	playery = player.global_position.y
	oldplayery = player.global_position.y

func  _physics_process(delta: float) -> void:
	if player.position.x < -256:
		$"../../..".never_O_B = false
		$"../../..".always_O_B = true
	playery = player.global_position.y
	if playery < oldplayery:
		oldplayery  = playery
	if camera.position.y > oldplayery:
		camera.position.y =clamp(lerp(camera.position.y,oldplayery,0.1),-2088+(512/2)+8,99999) 
	$"../../../Tiles/StuckTiles".position.y = camera.position.y


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	$"../../..".never_O_B = false
	$"../../..".always_O_B = true
