extends Sprite2D
class_name Slot

@export var collect_connect : Collectible

var spin_mode := true
signal stopped

@export var rate := 10
var current_val := 0

func _ready() -> void:
	collect_connect.body_entered.connect(stop)

func _physics_process(delta: float) -> void:
	if spin_mode:
		current_val += 1
		if current_val > rate:
			frame = (frame + 1) % 10
			current_val = 0

func stop(placehold):
	spin_mode = false
	stopped.emit()
