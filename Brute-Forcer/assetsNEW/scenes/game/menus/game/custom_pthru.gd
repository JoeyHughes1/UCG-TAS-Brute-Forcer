extends GameScene
class_name customPThru

var master : Master

const savePath = "user://customLevelStats.json"

static var current: customPThru

static var test_mode := false
static var test_level : PackedScene
static var test_levelname := ""
static var test_id := 0

var pthru_data : PthruData
var pthru_HUD : PthruHUD
var mod_data : Modifiers

var saveData = {
	
}

var customLevel = preload("uid://imlp0odeve5j")
var levelNames = []

var current_level : Level
var folder := ""
var levelNum := 0

var game_active := false

enum LEVEL_TRANSITION {
	NORMAL = 0,
	RESET = 1,
	SKIP = 2,
	WIN_RESET = 3
}

func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null


func save():
	var file = FileAccess.open(savePath, FileAccess.WRITE)
	var json_string = JSON.stringify(saveData)
	file.store_string(json_string)
	file.close()

func _ready() -> void:
	if !FileAccess.file_exists(savePath):
		var file = FileAccess.open(savePath, FileAccess.WRITE)
		var json_string = JSON.stringify(saveData)
		file.store_string(json_string)
		file.close()
	else:
		var save_file = FileAccess.open(savePath, FileAccess.READ)
		var json_string = save_file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			push_error("JSON parse error ", json.get_error_message(), " on line ", json.get_error_line())
			return
		saveData = json.get_data()
	master = get_parent()
	master.menu_bg.visible = false
	levelNum = master.customIdx
	folder = master.customPath
	levelNames = master.customLevelNames
	var p : PthruData = PthruData.new()
	p.pthru_name = "Custom Level Playtrough"
	p.player_name = "Cat"
	p.editor = true
	p.furthest_world_ID = 7
	p.furthest_level_ID = 999999
	p.modifiers = Modifiers.new()
	master.game_data.current_pthru = p
	pthru_data = p
	mod_data = pthru_data.modifiers
	game_active = true
	level_switch(LEVEL_TRANSITION.NORMAL)


func _process(delta: float) -> void:
	if game_active:
		
		pthru_data.total_time += delta
		#pthru_HUD.ttime_text.text = Utils.format_seconds_speedrun(pthru_data.total_time)

func level_switch(trans_mode : LEVEL_TRANSITION):
	#Level Exit
	if current_level != null:
		#pthru_HUD.tscore_text.text = " [wave connected=0]" + str(Master.game_data.current_pthru.total_score) + " !"
		match trans_mode:
			LEVEL_TRANSITION.SKIP:
				$Sounds/skip.play()
				levelNum += 1
			LEVEL_TRANSITION.NORMAL:
				levelNum += 1
		master.thinker.visible = true
		current_level.queue_free()
	#Next
	if levelNum >= levelNames.size():
		switch.emit(master.GameScenes.EDITOR_RESULTS)
		return
	current_level = customLevel.instantiate() as Level
	current_level.mod_data = mod_data
	current_level.levelPath = folder + "/" + levelNames[levelNum]
	if current_level.final_ghost_level:
		master.thinker.visible = false
	current_level.test_mode = false
	current_level.progress.connect(level_switch)
	current_level.pause.connect(pause_game)
	add_child.call_deferred(current_level)
	#play_music.emit(current_level.song)

func pause_game():
	play_music.emit(Master.Music.IGNORE, 0.75, current_level.metronome_level)
	overlay.emit(Master.GameScenes.PAUSE_MENU, 2)

func on_overlay_return(state : int = 0):
	play_music.emit(Master.Music.IGNORE, 1.0)
	match state:
		-200:
			current_level.player.hit_dir.visible = false
			current_level.HUD.crosshair.visible = false
