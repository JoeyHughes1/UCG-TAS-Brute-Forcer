class_name UnlockPresent
extends Node2D


signal present_opened()


@export var unlock_icons: Dictionary[StringName, Texture2D] = {
	&"game_peak_hunter": preload("res://icon.svg"),
	
	&"mode_endless": preload("res://icon.svg"),
	&"mode_editor": preload("res://icon.svg"),
	
	&"mod_easy_mode": preload("res://icon.svg"),
	&"mod_hard_mode": preload("res://icon.svg"),
	&"mod_burst": preload("res://icon.svg"),
	&"mod_telekinesis": preload("res://icon.svg"),
	&"mod_buddy": preload("res://icon.svg"),
	&"mod_parry": preload("res://icon.svg"),
	&"mod_jumpy": preload("res://icon.svg"),
	&"mod_dizzy": preload("res://icon.svg"),
	&"mod_missiles": preload("res://icon.svg"),
	&"mod_sticky": preload("res://icon.svg"),
	&"mod_god": preload("res://icon.svg"),
	
	&"extra_catartist": preload("res://icon.svg"),
	&"minigame_bartbash": preload("res://icon.svg"),
	&"minigame_meowl": preload("res://icon.svg"),
	&"minigame_uncannydash": preload("res://icon.svg"),
	
	&"extra_costumes": preload("res://icon.svg"),
	&"extra_mystery_phone": preload("res://icon.svg"),
	&"extra_sound_test": preload("res://icon.svg"),
	
	&"costume__blank": preload("res://icon.svg"),
	&"costume_canny": preload("res://icon.svg"),
	&"costume_uncanny": preload("res://icon.svg"),
	&"costume_ms_canny": preload("res://icon.svg"),
	&"costume_retro": preload("res://icon.svg"),
	&"costume_dog": preload("res://icon.svg"),
	&"costume_veteran": preload("res://icon.svg"),
	&"costume_cannydigo": preload("res://icon.svg"),
	&"costume_rainbow": preload("res://icon.svg"),
	&"costume_king": preload("res://icon.svg"),
	&"costume_catfish": preload("res://icon.svg"),
	&"costume_builder": preload("res://icon.svg"),
	&"costume_nothing": preload("res://icon.svg"),
	&"costume_copycat": preload("res://icon.svg"),
	
	&"costume_arleling": preload("res://icon.svg"),
	&"costume_bingus": preload("res://icon.svg"),
	&"costume_minnie": preload("res://icon.svg"),
	&"costume_rudy": preload("res://icon.svg"),
	&"costume_chen": preload("res://icon.svg"),
	&"costume_pig": preload("res://icon.svg"),
	&"costume_ploobie": preload("res://icon.svg"),
	&"costume_robert": preload("res://icon.svg"),
	&"costume_swag": preload("res://icon.svg"),
	&"costume_true": preload("res://icon.svg"),
	&"costume_wires": preload("res://icon.svg"),
	
	&"songs_fields": preload("res://icon.svg"),
	&"songs_cosmic": preload("res://icon.svg"),
}


@onready var icon: TextureRect = $UnlockDetails/VBoxContainer/Icon
@onready var unlock_name: Label = $UnlockDetails/VBoxContainer/Name
@onready var description: Label = $UnlockDetails/VBoxContainer/Description


func open(unlock: StringName) -> void:
	%Icon.texture = unlock_icons.get(unlock, null)
	%Icon.material = null
	if unlock.begins_with("costume_"):
		var id := StringName(unlock.trim_prefix("costume_"))
		var costume := Utils.costumes[id]
		%Icon.texture = costume.graphic
		%Icon.material = costume.material
	var type = unlock.get_slice("_", 0)
	unlock_name.text = "%s  %s" % [tr("UNLOCK_T_" + type), tr("UNLOCK_" + unlock)]
	var desc_key = "UNLOCK_D_" + unlock
	description.text = tr(desc_key)
	if description.text == desc_key:
		description.text = tr("UNLOCK_D_" + type)
	$AnimationPlayer.play(&"explode")


func reset() -> void:
	$AnimationPlayer.play(&"RESET")


func _emit_opened() -> void:
	present_opened.emit()
