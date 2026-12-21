extends GameScene
class_name PauseMenu

@onready var button_group = $CanvasLayer/PauseButtons

enum Modes {
	NORMAL = 0,
	ENDLESS = 1,
	EDITOR = 2
}

var mode : Modes

func _ready() -> void:
	$sound.play()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	for i in button_group.get_children():
		if i is not PauseButton:
			continue
		if i.does_overlay:
			i.pressed.connect(overlay.emit.bind(i.GO_TO, i.with_state))
		elif i.does_back:
			i.pressed.connect(back.emit.bind(-200))
		else:
			i.pressed.connect(i.write)
			i.pressed.connect(switch.emit.bind(i.GO_TO))
	match state:
		1:
			$CanvasLayer/PauseButtons/ToSelect.visible = false
			$CanvasLayer/PauseButtons/ToSelect2.visible = false
			$CanvasLayer/PauseButtons/ToMenu.visible = false
			$CanvasLayer/PauseButtons/ToMenu2.visible = false
			$CanvasLayer/PauseButtons/PeakHuntToggle.visible = false
		2:
			$CanvasLayer/PauseButtons/ToSelect.visible = false
			$CanvasLayer/PauseButtons/ToMenu.visible = false
			$CanvasLayer/PauseButtons/ToMenu2.visible = false
			$CanvasLayer/PauseButtons/ToMenuEndless.visible = false
			$CanvasLayer/PauseButtons/PeakHuntToggle.visible = false
		_:
			$CanvasLayer/PauseButtons/ToMenu2.visible = false
			$CanvasLayer/PauseButtons/ToMenuEndless.visible = false
			$CanvasLayer/PauseButtons/ToSelect2.visible = false
			$CanvasLayer/PauseButtons/PeakHuntToggle.visible = \
				Master.save_data.unlocks[&"game_peak_hunter"]
			$CanvasLayer/PauseButtons/PeakHuntToggle.button_pressed = \
				PThru.current.peak_hunter
	mode = state

func _physics_process(delta: float) -> void:
	if $CanvasLayer.visible and Input.is_action_just_pressed("Pause"):
		back.emit(-200)
	elif Input.is_action_just_pressed("Skip"):
		$CanvasLayer.visible = !$CanvasLayer.visible
		$SSLayer.visible = !$SSLayer.visible
	elif mode == Modes.NORMAL and Input.is_action_pressed(&"Restart") and Input.is_action_pressed(&"Skip") and Input.is_action_just_pressed(&"delete"):
		overlay.emit(Master.GameScenes.CONFIRM, 3)


func _on_peak_hunt_toggle_toggled(toggled_on: bool) -> void:
	PThru.current.peak_hunter = toggled_on
	PThru.current.current_level.HUD.update_peak_thinker()
