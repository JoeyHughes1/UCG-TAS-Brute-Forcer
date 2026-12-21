extends Menu


var settings_changed := false:
	set(value):
		settings_changed = value
		save_button.disabled = not settings_changed


@onready var description: Label = %Description

@onready var fullscreen_toggle: CheckButton = %FullscreenToggle
@onready var lang_selector: OptionButton = %LangSelector

@onready var invert_shot_toggle: CheckButton = %InvertShotToggle
@onready var buffer_shot_toggle: CheckButton = %BufferShotToggle

@onready var sensitivity_percent: Label = %SensitivityPercent
@onready var sensitivity_slider: HSlider = %SensitivitySlider

@onready var master_percent: Label = %MasterPercent
@onready var master_slider: HSlider = %MasterSlider
@onready var music_percent: Label = %MusicPercent
@onready var music_slider: HSlider = %MusicSlider
@onready var sound_percent: Label = %SoundPercent
@onready var sound_slider: HSlider = %SoundSlider

@onready var save_button: Button = %SaveButton

@onready var sfx_beep: AudioStreamPlayer = %SFXBeep

@onready var mods_button: TextureButton = $UILayer/ModsButton


func _ready():
	super()
	
	fullscreen_toggle.button_pressed = Settings.fullscreen
	lang_selector.select(Settings.LANGS.find(Settings.language))
	
	sensitivity_slider.value = Settings.power_sensitivity
	invert_shot_toggle.button_pressed = Settings.invert_shot
	buffer_shot_toggle.button_pressed = Settings.buffer_shot
	
	master_slider.value = Settings.master_volume
	music_slider.value = Settings.music_volume
	sound_slider.value = Settings.sound_volume
	
	settings_changed = false
	
	if state == 1:
		mods_button.queue_free()


func _on_ui_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		description.text = "..."


func _on_save_set_pressed():
	Settings.save_settings()


func _on_fullscreen_toggle_toggled(toggled_on: bool) -> void:
	Settings.fullscreen = toggled_on
	settings_changed = true


func _on_lang_selector_item_selected(index: int) -> void:
	Settings.language = Settings.LANGS[index]
	settings_changed = true


func _on_sensitivity_slider_value_changed(value: float) -> void:
	Settings.power_sensitivity = value
	settings_changed = true
	sensitivity_percent.text = "%d%%" % int(value * 100.0)


func _on_master_slider_value_changed(value: float) -> void:
	Settings.master_volume = value
	settings_changed = true
	master_percent.text = "%d%%" % int(value * 100.0)
	sfx_beep.play()


func _on_music_slider_value_changed(value: float) -> void:
	Settings.music_volume = value
	settings_changed = true
	music_percent.text = "%d%%" % int(value * 100.0)


func _on_sound_slider_value_changed(value: float) -> void:
	Settings.sound_volume = value
	settings_changed = true
	sound_percent.text = "%d%%" % int(value * 100.0)
	sfx_beep.play()

func _on_mods_button_pressed() -> void:
	switch.emit(Master.GameScenes.MODS_MENU)


func _on_invert_shot_toggle_toggled(toggled_on: bool) -> void:
	Settings.invert_shot = toggled_on
	settings_changed = true


func _on_buffer_shot_toggle_toggled(toggled_on: bool) -> void:
	Settings.buffer_shot = toggled_on
	settings_changed = true
