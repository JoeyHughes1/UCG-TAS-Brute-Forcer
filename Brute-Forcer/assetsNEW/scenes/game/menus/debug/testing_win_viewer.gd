extends Menu


@export_group("Internal References")
@export var _level_buttons: Control
@export var _level_requirements: Control
@export var _level_name: Label
@export var _par: Label
@export var _time: Label
@export var _ranks: Array[Label]
@export var _worst_score: Label
@export var _best_score: Label
@export var _avg_score: Label
@export var _wins_container: Control


var play_data: Dictionary[String, LevelWins] = {}

func _on_files_selected(paths: PackedStringArray) -> void:
	play_data = {}
	for p in paths:
		var pthru = PthruData.load_from_file(p)
		for w in pthru.level_datas:
			var world: PthruData.WorldData = pthru.level_datas[w]
			for l in world.levels:
				var level = "%d-%d" % [w, l + 1]
				if not play_data.has(level):
					play_data[level] = LevelWins.new()
					play_data[level].world_id = w
					play_data[level].level_id = l
				var level_data = world.levels[l]
				for win in level_data.testing_wins:
					play_data[level].wins.append(win)
					play_data[level].names.append(pthru.player_name)
	
	_populate_buttons()


func _populate_buttons() -> void:
	for child in _level_buttons.get_children():
		child.queue_free()
	for level in play_data:
		var button = Button.new()
		button.text = level
		button.pressed.connect(_show_data.bind(level))
		_level_buttons.add_child(button)


func _show_data(level_num: String) -> void:
	_show_level_info(level_num)
	
	for child in _wins_container.get_children():
		child.queue_free()
	
	var worst: int = 1000000
	var best: int = 0
	var avg: int = 0
	
	for w in play_data[level_num].wins.size():
		var win = play_data[level_num].wins[w]
		if win.final_score < worst:
			worst = win.final_score
		if win.final_score > best:
			best = win.final_score
		avg += win.final_score
		
		var row = HBoxContainer.new()
		
		var pname = Label.new()
		pname.text = play_data[level_num].names[w]
		pname.custom_minimum_size.x = 128.0
		row.add_child(pname)
		
		var strokes = Label.new()
		strokes.text = " Strokes: %d " % win.strokes
		strokes.custom_minimum_size.x = 96.0
		row.add_child(strokes)
		
		var time = Label.new()
		time.text = " Time: %02d:%02d " % [int(win.time) / 60, int(win.time) % 60]
		time.custom_minimum_size.x = 128.0
		row.add_child(time)
		
		var bonus = Label.new()
		bonus.text = " Bonus: %d " % win.level_bonus
		bonus.custom_minimum_size.x = 128.0
		row.add_child(bonus)
		
		var final = Label.new()
		final.text = " Final: %d " % win.final_score
		final.custom_minimum_size.x = 100.0
		row.add_child(final)
		
		_wins_container.add_child(row)
	
	avg /= play_data[level_num].wins.size()
	
	_worst_score.text = str(worst)
	_best_score.text = str(best)
	_avg_score.text = str(avg)


func _show_level_info(level_num: String) -> void:
	# can't get this info if the worlds aren't loaded, bud
	_level_requirements.visible = is_instance_valid(Master.game_data)
	if Master.game_data.worlds.is_empty():
		_level_name.text = "WORLD DATA NOT LOADED"
		return
	
	var wins = play_data[level_num]
	var scene = Master.game_data.worlds[wins.world_id].get_level(wins.level_id)
	var instance = scene.instantiate()
	
	var level = instance as Level
	if level:
		_level_name.text = level_num + ": " + tr("GAME_Level" + level.ID)
		_par.text = str(level.par)
		_time.text = "%02d:%02d" % [int(level.on_time) / 60, int(level.on_time) % 60]
		for i in _ranks.size():
			_ranks[i].text = str(level.rank_reqs[i + 2])
	
	instance.free()


class LevelWins:
	var world_id: int
	var level_id: int
	var wins: Array[PthruLevelData.WinEntry] = []
	var names: Array[String] = []
