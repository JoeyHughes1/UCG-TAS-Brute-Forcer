extends Resource
class_name World


@export var world_index : int
@export var world_display_char : String


var world_ID : String
var world_name : String

var regular_levels : Array[PackedScene]
var bonus_levels : Array[PackedScene]

var levels : Array[PackedScene] = []

var load_task : int

var _level_paths := PackedStringArray()


func total_levels() -> int:
	return levels.size()


func get_level(index: int) -> PackedScene:
	while levels[index] == null:
		pass
	return levels[index]


func load_world(path: String) -> void:
	var level_files := Utils.filter_strings(
		ResourceLoader.list_directory(path),
		func(s: String) -> bool:
			return s.ends_with(".tscn")
	)
	levels.resize(level_files.size())
	load_task = WorkerThreadPool.add_group_task(
		(func(i: int):
			levels[i] = load(path.path_join(level_files[i]))
			),
		levels.size(), -1, true
	)
	WorkerThreadPool.wait_for_group_task_completion(load_task)
	for file in level_files:
		var level_path := path.path_join(file)
		_level_paths.append(level_path)
		#ResourceLoader.load_threaded_request(level_path, "", true)
