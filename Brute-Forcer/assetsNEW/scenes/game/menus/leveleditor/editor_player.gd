extends GameScene
class_name EditorLevelPlayer

var master : Master
var current_level : Level
static var savePath = "user://customLevelStats.json"
@export var music : Master.Music
var folders = []
#var path = "E:/GodotExport/ucgLevels" # DANGER PLACEHOLDER!!!!!! TODO WATCH OUT ETC 
static var path = "user://custom_levels"
var selected_ID = ""

@export var rank1Icon : Texture2D
@export var rank2Icon : Texture2D
@export var rank3Icon : Texture2D
@export var rank4Icon : Texture2D
@export var rank5Icon : Texture2D

func _ready() -> void:
	master = get_parent()
	master.update_mods(Modifiers.new()) # remove any modifiers
	play_music.emit(music)
	master = get_parent()
	for i in DirAccess.get_directories_at(path):
		var files := DirAccess.get_files_at(path.path_join(i))
		if files.has("info.json"):
			var file = FileAccess.open(path + "/" + i + "/info.json", FileAccess.READ)
			var json_string = file.get_as_text()
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			if not parse_result == OK:
				push_error("JSON parse error ", json.get_error_message(), " on line ", json.get_error_line())
				return
			var data = json.get_data()
			folders.push_back(i)
			var d = $ScrollContainer/VBoxContainer/Control.duplicate()
			$ScrollContainer/VBoxContainer.add_child(d)
			d.show()
			d.get_child(0).file = path + "/" + i 
			if "name" in data:
				d.get_child(0).get_child(2).text = data.name
			if "author" in data:
				d.get_child(0).get_child(6).text = "by " + data.author
			if "desc" in data:
				d.get_child(0).get_child(5).text = data.desc
			if files.has("icon.png"):
				d.get_child(0).get_child(0).texture = load_image(path + "/" + i  + "/icon.png")
			if files.has("icon.jpg"):
				d.get_child(0).get_child(0).texture = load_image(path + "/" + i  + "/icon.jpg")
			var levelList = []
			var idx = -1
			for level in files:
				file = FileAccess.open(path + "/" + i + "/" + level, FileAccess.READ)
				json_string = file.get_as_text()
				json = JSON.new()
				parse_result = json.parse(json_string)
				if not parse_result == OK:
					push_error("JSON parse error ", json.get_error_message(), " on line ", json.get_error_line())
					continue
				data = json.get_data()
				if "id" in data && "world" in data:
					levelList.append(level)
			for level in files:
				if level.ends_with(".json") && level != "info.json":
					file = FileAccess.open(path.path_join(i).path_join(level), FileAccess.READ)
					json_string = file.get_as_text()
					json = JSON.new()
					parse_result = json.parse(json_string)
					if not parse_result == OK:
						push_error("JSON parse error ", json.get_error_message(), " on line ", json.get_error_line())
						continue
					data = json.get_data()
					if "id" in data && "world" in data:
						idx += 1
						var lvl = d.get_child(1).get_child(0).get_child(0).duplicate()
						print(lvl)
						d.get_child(1).get_child(0).add_child(lvl)
						lvl.idx = idx
						lvl.file = path + "/" + i 
						lvl.worldName = i
						lvl.list = levelList
						lvl.show()
						lvl.text = data.world + "-" + data.id
						file.store_string(json_string)
						file.close()	
						var save_file = FileAccess.open(savePath, FileAccess.READ)
						if save_file == null:
							continue
						var rjson_string = save_file.get_as_text()
						var rjson = JSON.new()
						var rparse_result = rjson.parse(rjson_string)
						var saveData = rjson.get_data()
						var key = i + level
						if saveData.has(key + "_score"):
							lvl.get_child(0).text = "Score: " + str(int(saveData.get(key + "_score")))
							if "rank1" in data:
								if saveData.get(key + "_score") >= data.rank1:
									lvl.icon = rank1Icon
									lvl.self_modulate = Color.YELLOW
									continue
							if "rank2" in data:
								if saveData.get(key + "_score") >= data.rank2:
									lvl.icon = rank2Icon
									lvl.self_modulate = Color.WHITE
									continue
							if "rank3" in data:
								if saveData.get(key + "_score") >= data.rank3:
									lvl.icon = rank3Icon
									lvl.self_modulate = Color.WHITE
									continue
							if "rank4" in data:
								if saveData.get(key + "_score") >= data.rank4:
									lvl.icon = rank4Icon
									lvl.self_modulate = Color.WHITE
									continue
							if saveData.get(key + "_score") > 0:
								lvl.icon = rank5Icon
								lvl.self_modulate = Color.WHITE
						else:
							lvl.self_modulate = Color.DIM_GRAY
func load_image(path: String):
	var image = Image.load_from_file(path)
	image.resize(96,96)
	var texture = ImageTexture.create_from_image(image)
	return texture


func start(path,idx, levelNames,worldName):
	if path != null:
		master.customWorldName = worldName
		master.customLevelNames = levelNames
		master.customPath = path
		master.customIdx = idx
		switch.emit(Master.GameScenes.EDITOR_PTHRU, 0)
	else:
		push_error("That path's NOTHING! Go fuck yourself!")
