extends CustomButton

@export var required_unlock: StringName = &""
## If not empty, will be shown in place of [member sub_text] as an unlock hint.
@export var locked_sub_text: String = ""

func _init() -> void:
	pressed.connect(_on_pressed)

func _ready():
	sprite.texture = icon_texture
	main_label.text = main_text
	sub_label.text = sub_text
	
	if not Master.save_data.unlocks.get(required_unlock, true):
		disabled = true
		sprite.hide()
		focus_mode = Control.FOCUS_NONE
		$Locked.show()
		if not locked_sub_text.is_empty():
			main_label.text = tr("MENU_Locked")
			sub_label.text = tr(locked_sub_text)

func _on_pressed() -> void:
	Master.play_select_sound()
