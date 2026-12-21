extends CheckButton
class_name ModifierButton

@export var mod_name : StringName
@export var buttons_to_off : Array[ModifierButton]

func _ready() -> void:
	if not Master.save_data.unlocks.get(StringName("mod_" + mod_name)):
		disabled = true
		focus_mode = Control.FOCUS_NONE

func _on_pressed() -> void:
	if button_pressed:
		for i in buttons_to_off:
			i.button_pressed = false
