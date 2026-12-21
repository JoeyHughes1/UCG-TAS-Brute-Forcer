extends Node

## checks for example world and unzips it if it doenst exist.

func _ready() -> void:
	if DirAccess.dir_exists_absolute(EditorLevelPlayer.path.path_join("ExampleWorld")):
		print("example world EXISTS!")
	else:
		print("no example world found. unzipping...")
		extract_all_from_zip()

## i copied this from the docs

func extract_all_from_zip():
	if !DirAccess.dir_exists_absolute(EditorLevelPlayer.path):
		DirAccess.make_dir_absolute(EditorLevelPlayer.path)
	var reader = ZIPReader.new()
	reader.open("res://assetsNEW/special/ExampleWorld.zip")

	var root_dir = DirAccess.open(EditorLevelPlayer.path)

	var files = reader.get_files()
	for file_path in files:
		if file_path.ends_with("/"):
			root_dir.make_dir_recursive(file_path)
			continue
		root_dir.make_dir_recursive(root_dir.get_current_dir().path_join(file_path).get_base_dir())
		var file = FileAccess.open(root_dir.get_current_dir().path_join(file_path), FileAccess.WRITE)
		var buffer = reader.read_file(file_path)
		file.store_buffer(buffer)
