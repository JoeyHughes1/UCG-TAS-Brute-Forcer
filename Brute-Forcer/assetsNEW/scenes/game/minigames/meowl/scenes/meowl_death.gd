extends MinigameScene
class_name MeowlDeath

var exit_mode := false

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Click") and !exit_mode:
		exit_mode = true
	
	if !exit_mode and $Meowl.modulate.a8 < 255:
		$Meowl.modulate.a8 += 5
	else:
		if $Meowl.modulate.a8 > 0:
			$Meowl.modulate.a8 -= 5
		else:
			switch.emit(MeowlGame.GameScenes.GAME)
