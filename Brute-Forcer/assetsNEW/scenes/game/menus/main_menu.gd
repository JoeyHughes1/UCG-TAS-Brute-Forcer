extends Menu

func _ready() -> void:
	super()
	if state == 1:
		overlay.emit(Master.GameScenes.SETTINGS_MENU)
