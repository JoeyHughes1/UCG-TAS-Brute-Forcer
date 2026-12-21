extends Menu


const MOD_BUTTON = preload("res://assetsNEW/scenes/menu_objects/buttons/mod_button.tscn")


@export_group("Internal References")
@export var _disabled_mods: Control
@export var _enabled_mods: Control
@export var _activation_toggle: CheckButton


func _ready() -> void:
	play_music.emit(music)
	_activation_toggle.button_pressed = ModLoader.activated
	
	# populate buttons for enabled mods
	for id in ModLoader.enabled:
		var mod = ModLoader.mods.get(id, null)
		if not mod:
			continue
		
		var button = MOD_BUTTON.instantiate()
		button.mod = mod
		_connect_button_signals(button)
		_enabled_mods.add_child(button)
	
	# populate buttons for disabled mods
	for id in ModLoader.mods:
		if id in ModLoader.enabled:
			continue
		
		var mod = ModLoader.mods[id]
		var button = MOD_BUTTON.instantiate()
		button.mod = mod
		_connect_button_signals(button)
		_disabled_mods.add_child(button)


func _connect_button_signals(button: ModButton) -> void:
	button.enabled.connect(_on_mod_enabled.bind(button))
	button.disabled.connect(_on_mod_disabled.bind(button))
	button.ordered_up.connect(_on_mod_ordered_up.bind(button))
	button.ordered_down.connect(_on_mod_ordered_down.bind(button))


func _on_mod_enabled(button: ModButton) -> void:
	button.reparent(_enabled_mods)

func _on_mod_disabled(button: ModButton) -> void:
	button.reparent(_disabled_mods)


func _on_mod_ordered_up(button: ModButton) -> void:
	_enabled_mods.move_child(button, button.get_index() - 1)

func _on_mod_ordered_down(button: ModButton) -> void:
	_enabled_mods.move_child(button, button.get_index() + 1)


func _on_mods_enabled_toggled(toggled_on: bool) -> void:
	ModLoader.activated = toggled_on


func _on_apply_pressed() -> void:
	ModLoader.save_config()
	ModLoader.quit_cleanly()
	if OS.create_instance(PackedStringArray()) != -1:
		get_tree().quit()
