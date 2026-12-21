extends Node


const MODS_DIR := "user://mods/"
const CONFIG_PATH := "user://mods.json"


## True if mods should be loaded and activated.
var activated := false
## True if the game crashed in a modded state last time.
var crashed := false

## Metadata for discovered mods.
var mods: Dictionary[String, Mod] = {}
## Which mods are enabled.
var enabled: Array[String]
## Mod IDs that are used by multiple mod files.
## Each id maps to an array of Mod metadata structures.
var conflicted: Dictionary[String, Array] = {}


func _init() -> void:
	pass


func quit_cleanly() -> void:
	pass


func save_config() -> void:
	pass


func _load_config() -> void:
	pass


func _populate_mods() -> void:
	pass


func _activate_mods() -> void:
	pass


class Mod:
	var id: String = "[unset]"
	var version: String = "[unset]"
	var name: String = "[unset]"
	var author: String = "[unset]"
	var description: String = "[unset]"
	
	var path: String = ""
	var mod_script: String = ""
	
	static func from_json(json: String) -> Mod:
		var dict = JSON.parse_string(json)
		if dict is Dictionary:
			return from_dict(dict)
		else:
			return null
	
	static func from_dict(dict: Dictionary) -> Mod:
		var new = Mod.new()
		
		new.id = dict.get("id", new.id)
		new.version = dict.get("version", new.version)
		new.name = dict.get("name", new.name)
		new.author = dict.get("author", new.author)
		new.description = dict.get("description", new.description)
		new.mod_script = dict.get("mod_script", new.mod_script)
		
		return new
