extends GameScene
class_name ConfirmPrompt

@onready var header := $CanvasLayer/Header as Label

func _ready():
	header.text = tr("MENU_Confirm" + str(state))

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Pause"):
		back.emit()

func _on_yes_button_pressed() -> void:
	match state:
		1:#Pthru Delete Prompt
			back.emit(PthruSelect.OUTCOMES.PTHRU_DELETED)
		2:#Level Editor Back Prompt
			switch.emit(Master.GameScenes.EDITOR_MENU)
		3:#Pthru Reset Prompt
			Master.game_data.current_pthru.reset_pthru()
			switch.emit(Master.GameScenes.PTHRU_MANAGER, 0)
		_:
			pass

func _on_no_button_pressed() -> void:
	back.emit()
