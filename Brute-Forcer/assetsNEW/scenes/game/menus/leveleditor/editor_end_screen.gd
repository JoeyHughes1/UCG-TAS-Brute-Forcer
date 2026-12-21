extends GameScene
class_name EditorEndScreen

var master : Master
const savePath = "user://customLevelStats.json"
var test = false
@export var music : Master.Music

func _ready() -> void:
	master = get_parent()
	master.update_mods(Modifiers.new()) # remove any modifiers
	$Label.position.y -=  400
	$Label2.position.y +=  300
	var tween = create_tween().set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property($Label, "position", Vector2($Label.position.x,144), 2.0)
	var tween2 = create_tween().set_trans(Tween.TRANS_ELASTIC)
	tween2.tween_property($Label2, "position", Vector2($Label2.position.x,208), 2.5)
	tween2.tween_property($REALBackButton, "position", Vector2($REALBackButton.position.x,472), 1.5)
	master = get_parent()
	play_music.emit(music)
	var skips = 0
	var strokes = 0
	var score = 0
	var time = 0
	var peaks = 0
	#get stats
	var save_file = FileAccess.open(savePath, FileAccess.READ)
	var rjson_string = save_file.get_as_text()
	var rjson = JSON.new()
	var rparse_result = rjson.parse(rjson_string)
	var saveData = rjson.get_data()
	for i in master.customLevelNames.size():
		var key = master.customWorldName + master.customLevelNames[i] 
		if saveData.has(key + "_time"):
			time += int(saveData.get(key + "_time")) # add time
		if saveData.has(key + "_strokes"):
			strokes  += int(saveData.get(key + "_strokes")) # add strokes!
		if saveData.has(key + "_score"):
			var s = int(saveData.get(key + "_score"))
			if key + "_rank1" in saveData:
				if saveData.get(key + "_score") >= saveData.get(key + "_rank1"):
					peaks += 1
			if s == 0:
				skips += 1 #score too bad? must be a skip bro (or you're slappy happy)
			score += s # get score total
		else:
			skips += 1 # doesnt even have score? skip! never played taht shit!
	if master.customWorldName == "ExampleWorld" && skips == 0:
		print("skips is 0 awarding costume.")
		master.current.award_unlock( &"costume_builder")
	$Label2.text = tr("GAME_CustomSkips").format({"skips" : str(skips) + "/" + str(master.customLevelNames.size())}) + "\n"
	$Label2.text += tr("GAME_CustomPeaks").format({"peaks" : str(peaks) + "/" + str(master.customLevelNames.size())}) + "\n"
	$Label2.text += tr("GAME_CustomStrokes").format({"strokes" : str(strokes)}) + "\n"
	$Label2.text += tr("GAME_CustomScore").format({"score" : str(score)}) + "\n"
	$Label2.text += tr("GAME_CustomTime").format({"time" : Utils.format_seconds(time)}) + "\n"
	var files := DirAccess.get_files_at(master.customPath)
	if files.has("icon.png"):
		$TextureRect/Sprite2D.texture = load_image(master.customPath.path_join("icon.png"))
	if files.has("info.json"):
		var file = FileAccess.open(master.customPath.path_join("info.json"), FileAccess.READ)
		var json_string = file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			push_error("JSON parse error ", json.get_error_message(), " on line ", json.get_error_line())
			return
		var data = json.get_data()
		if "name" in data:
			$Label.text = tr("GAME_WorldClear").format({"world" : data.name})
func load_image(path: String):
	var image = Image.load_from_file(path)
	image.resize(512,512)
	var texture = ImageTexture.create_from_image(image)
	if texture == null:
		return null
	return texture
