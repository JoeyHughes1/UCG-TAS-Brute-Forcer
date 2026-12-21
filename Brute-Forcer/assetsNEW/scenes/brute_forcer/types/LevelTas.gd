## The shots for a particular level id
class_name LevelTas
extends Node

## The level_id this tas is for
var level_id: String = ""
## The list of shots in order for this tas
var shots: Array[Shot] = []

## Clones a LevelTas and returns the clone.
static func clone(other: LevelTas) -> LevelTas:
	var new = LevelTas.new()
	new.level_id = other.level_id
	new.shots.resize(other.shots.size())
	var idx = 0
	for shot in other.shots:
		# No need to clone shots
		new.shots[idx] = shot
		idx += 1
	
	return new

func _to_string() -> String:
	var string: String = ""
	string += "\"%s\": [" % level_id
	for shot in shots:
		string += "\n    " + str(shot) + ","
	string += "\n]"
	return string

func to_primitives() -> Dictionary:
	var shots_primitive = []
	for shot in shots:
		shots_primitive.push_back(shot.to_primitives())
	
	return {
		"level_id": level_id,
		"shots": shots_primitive
	}

func to_json(do_indent: bool = false) -> String:
	return JSON.stringify(to_primitives(), "\t" if do_indent else "", false, true)

## Returns this level tas as a key string, which uniquely identifies this level tas
func as_key_string() -> String:
	var key = level_id + ":" + shots[0].as_key_string()
	for i in range(1, shots.size()):
		key += ";" + shots[i].as_key_string()
	return key

## Creates the level tas described the given key string
static func from_key_string(key: String) -> LevelTas:
	var pieces := key.split(":")
	
	var level_id := pieces[0]
	var tas := LevelTas.new()
	tas.level_id = level_id
	
	var shots := pieces[1].split(";")
	for shot_string in shots:
		tas.shots.append(Shot.from_key_string(shot_string))
	
	return tas

## Returns a new LevelTas, or null if something went wrong with parsing
static func from_dict(dict: Dictionary) -> LevelTas:
	var new_level_tas: LevelTas = LevelTas.new()
	
	var raw_level_id = dict.get("level_id", new_level_tas.level_id)
	var raw_shots_dict_array = dict.get("shots", [])
	
	if raw_level_id is not String:
		push_error("Level TAS 'level_id' was not a string")
		return null
	if raw_shots_dict_array is not Array:
		push_error("Level TAS 'shots' was not an array")
		return null
	
	for raw_shot_dict in raw_shots_dict_array:
		if raw_shot_dict is not Dictionary:
			push_error("Level TAS shot was not an object")
			return null
		var shot = Shot.from_dict(raw_shot_dict)
		if shot == null:
			return null
		new_level_tas.shots.push_back(shot)
	
	new_level_tas.level_id = raw_level_id
	
	return new_level_tas

## Creates a LevelTas from a JSON string. Or null if something went wrong.
static func from_json(json: String) -> LevelTas:
	var parsed_json = JSON.parse_string(json)
	if parsed_json == null:
		print("Parsing LevelTas from JSON failed: Failed to parse JSON.")
		return null
	if parsed_json is not Dictionary:
		print("Parsing LevelTas from JSON failed: JSON was not an object.")
		return null
	return from_dict(parsed_json)
