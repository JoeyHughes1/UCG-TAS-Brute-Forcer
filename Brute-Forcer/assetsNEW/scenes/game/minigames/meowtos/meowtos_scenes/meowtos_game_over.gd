extends MinigameScene

signal motos_progress

func _ready():
	$Sounds/sfxGameOver.play()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Click") and $Sounds/musEnd.playing:
		parent.score = 0
		switch.emit(Meowtos.GameScenes.TITLE)

func _on_sfx_game_over_finished():
	$Results/ScoreValue.text = "\n[center][wave amp=80.0 freq=4.0 connected=0]" + str(parent.score)
	$GameOver.visible = false
	$Results.visible = true
	$Sounds/musEnd.play()
