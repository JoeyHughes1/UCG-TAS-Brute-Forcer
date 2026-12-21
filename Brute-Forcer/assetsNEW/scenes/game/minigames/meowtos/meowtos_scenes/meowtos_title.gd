extends MinigameScene

var title_progress := false

func _ready():
	title_sequence()

func title_sequence():
	$Sounds/musTitleTheme.play()
	while !title_progress:
		if Input.is_action_just_pressed("Click"):
			title_progress = true
		await get_tree().create_timer(0.01).timeout
	$howtoplay.visible = false
	$credit.text = "Credits 1"
	$Sounds/musTitleTheme.stop()
	$Sounds/sfxStart.play()

func _on_sfx_start_finished():
	parent.lives = 3
	switch.emit(Meowtos.GameScenes.LEVEL1)
