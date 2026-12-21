extends GameScene
class_name StartCracktro

#TODO: AAbsolutely EVERYTHING. Make all the buttons and stuff work and juice up the visuals

@onready var fullscreen = $CanvasLayer/UI/VBoxContainer/Settings/Fullscreen/FullscreenBox as CheckBox
@onready var master_slider = $CanvasLayer/UI/VBoxContainer/Settings/Master/MasterSlider as HSlider
@onready var master_volumeT = $CanvasLayer/UI/VBoxContainer/Settings/Master/MasterVolumeText as Label
@onready var master_percentT = $CanvasLayer/UI/VBoxContainer/Settings/Master/MasterPercent as Label

@onready var sound_slider = $CanvasLayer/UI/VBoxContainer/Settings/Sound/SoundSlider as HSlider
@onready var sound_volumeT = $CanvasLayer/UI/VBoxContainer/Settings/Sound/SoundVolumeText as Label
@onready var sound_percentT = $CanvasLayer/UI/VBoxContainer/Settings/Sound/SoundPercent as Label

@onready var music_slider = $CanvasLayer/UI/VBoxContainer/Settings/Music/MusicSlider as HSlider
@onready var music_volumeT = $CanvasLayer/UI/VBoxContainer/Settings/Music/MusicVolumeText as Label
@onready var music_percentT = $CanvasLayer/UI/VBoxContainer/Settings/Music/MusicPercent as Label

@onready var language_selector: OptionButton = $CanvasLayer/UI/VBoxContainer/Settings/Language/LanguageSelector

@onready var master_hud: = get_node(^"../HUD") as CanvasLayer

func _ready() -> void:
	if master_hud:
		master_hud.offset.x = -256.0
	language_selector.select(Settings.LANGS.find(Settings.language))

func _on_start_game_pressed() -> void:
	Settings.save_settings()
	#TODO: Later pressing the button shouldn't cut immediately back to the loading screen,
	#There should be a visual and/or audio transition
	if master_hud:
		var tween = get_tree().create_tween()
		tween.tween_property($"../HUD", ^"offset:x", 0.0, 0.25).set_trans(Tween.TRANS_CUBIC)
	$Music.stop()
	back.emit()

func _on_fullscreen_box_pressed() -> void:
	Settings.fullscreen = fullscreen.button_pressed

func _on_master_slider_value_changed(value: float) -> void:
	Settings.master_volume = value / master_slider.max_value
	master_percentT.text = str(int(Settings.master_volume * 100)) + "%"
	$SFXBeep.play()

func _on_sound_slider_value_changed(value: float) -> void:
	Settings.sound_volume = value / sound_slider.max_value
	sound_percentT.text = str(int(Settings.sound_volume * 100)) + "%"
	$SFXBeep.play()

func _on_music_slider_value_changed(value: float) -> void:
	Settings.music_volume = value / music_slider.max_value
	music_percentT.text = str(int(Settings.music_volume * 100)) + "%"


func _on_language_selector_item_selected(index: int) -> void:
	Settings.language = Settings.LANGS[index]
