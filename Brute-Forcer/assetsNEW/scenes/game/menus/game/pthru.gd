extends GameScene
class_name PThru

var master : Master
@export var world_peak_unlocks : Dictionary[StringName, int] = {}

static var current: PThru

static var test_mode := false
static var test_level : PackedScene
static var test_levelname := ""
static var test_id := 0

var pthru_data : PthruData
var pthru_HUD : PthruHUD
var mod_data : Modifiers

var current_world : World
var current_level : Level

var current_world_ID : int = 0
var current_level_ID : int = 0

var game_active := false

static var peak_hunter := false

static var times_reset := 0

enum LEVEL_TRANSITION {
	NORMAL = 0,
	RESET = 1,
	SKIP = 2,
	WIN_RESET = 3,
	GOLDEN_TEE = 4,
}

func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null
	master.update_mods(Modifiers.new())

func _ready() -> void:
	master = get_parent()
	master.menu_bg.visible = false
	pthru_data = Master.game_data.current_pthru
	pthru_HUD = get_node("PthruHUD")
	pthru_HUD.tscore_text.text = " [wave connected=0]" + str(Master.game_data.current_pthru.total_score) + " !"
	pthru_HUD.tprism_text.text = str(Master.game_data.current_pthru.total_prisms)
	pthru_HUD.resets_text.text = str(pthru_data.total_resets)
	mod_data = pthru_data.modifiers
	times_reset = 0
	game_active = true
	current_world_ID = floor(state / 1000)
	current_level_ID = state % 1000
	current_world = Master.game_data.worlds[current_world_ID]
	level_switch(LEVEL_TRANSITION.NORMAL)
	await get_tree().process_frame
	master.update_mods(mod_data)

func level_switch(trans_mode : LEVEL_TRANSITION):
	#Level Exit
	if current_level != null:
		match trans_mode:
			LEVEL_TRANSITION.RESET:
				pthru_data.total_resets += 1
				pthru_HUD.resets_text.text = str(pthru_data.total_resets)
				times_reset += 1
			LEVEL_TRANSITION.WIN_RESET:
				for unlock in current_level.unlocks:
					Master.current.award_unlock(unlock)
				write_level_data(current_world_ID, current_level_ID, current_level.hideScoring)
				pthru_HUD.tscore_text.text = " [wave connected=0]" + str(Master.game_data.current_pthru.total_score) + " !"
				pthru_HUD.tprism_text.text = str(Master.game_data.current_pthru.total_prisms)
				times_reset = 0
			LEVEL_TRANSITION.SKIP:
				$Sounds/skip.play()
				if current_level.unlock_on_skip:
					for unlock in current_level.unlocks:
						Master.current.award_unlock(unlock)
				current_level_ID += 1
				times_reset = 0
			LEVEL_TRANSITION.NORMAL:
				for unlock in current_level.unlocks:
					Master.current.award_unlock(unlock)
				write_level_data(current_world_ID, current_level_ID, current_level.hideScoring)
				pthru_HUD.tscore_text.text = " [wave connected=0]" + str(Master.game_data.current_pthru.total_score) + " !"
				pthru_HUD.tprism_text.text = str(Master.game_data.current_pthru.total_prisms)
				current_level_ID += 1
				times_reset = 0
			LEVEL_TRANSITION.GOLDEN_TEE:
				for unlock in current_level.unlocks:
					Master.current.award_unlock(unlock)
				write_level_data(current_world_ID, current_level_ID, current_level.hideScoring)
				times_reset = 0
				return
		master.thinker.visible = true
		current_level.queue_free()
	
	#Next
	if !test_mode:
		if current_level_ID > current_world.total_levels() - 1:
			match current_world_ID:
				6:
					overlay.emit(Master.GameScenes.FINAL_RESULTS)
					play_music.emit(Master.Music.NONE, 1.0)
				5:
					if current_world_ID + 1 > Master.game_data.current_pthru.furthest_world_ID:
						Master.game_data.current_pthru.furthest_world_ID = current_world_ID + 1
						Master.game_data.current_pthru.furthest_level_ID = 0
					overlay.emit(Master.GameScenes.ENDING, current_world_ID)
					play_music.emit(Master.Music.NONE, 1.0)
				_:
					if current_world_ID + 1 > Master.game_data.current_pthru.furthest_world_ID:
						Master.game_data.current_pthru.furthest_world_ID = current_world_ID + 1
						Master.game_data.current_pthru.furthest_level_ID = 0
						overlay.emit(Master.GameScenes.WORLD_RESULTS, current_world_ID + 1000)
					else:
						overlay.emit(Master.GameScenes.WORLD_RESULTS, current_world_ID)
					play_music.emit(Master.Music.NONE, 1.0)
		else:
			if current_world_ID == Master.game_data.current_pthru.furthest_world_ID and current_level_ID > Master.game_data.current_pthru.furthest_level_ID:
				Master.game_data.current_pthru.furthest_level_ID = current_level_ID
			current_level = current_world.get_level(current_level_ID).instantiate()
			current_level.mod_data = mod_data
			if current_level.final_ghost_level:
				master.thinker.visible = false
			current_level.test_mode = false
			current_level.progress.connect(level_switch)
			current_level.pause.connect(pause_game)
			play_music.emit(current_level.music)
			LevelPreparer.prepare_level(current_level) # Brute-forcer added
			add_child.call_deferred(current_level)
	else:
		current_level = PThru.test_level.instantiate() as Level
		current_level.mod_data = mod_data
		if current_level.final_ghost_level:
			master.thinker.visible = false
		current_level.test_mode = false
		current_level.progress.connect(level_switch)
		current_level.pause.connect(pause_game)
		play_music.emit(current_level.music)
		add_child.call_deferred(current_level)

func is_level_peaked(world_id: int, level_id: int) -> bool:
	var level_data := pthru_data.get_level(PThru.current.current_world_ID, PThru.current.current_level_ID)
	return level_data.rank == 5

func pause_game():
	play_music.emit(Master.Music.IGNORE, 0.75, current_level.metronome_level)
	overlay.emit(Master.GameScenes.PAUSE_MENU)

func on_overlay_return(state : int = 0):
	play_music.emit(Master.Music.IGNORE, 1.0)
	match state:
		-200:
			current_level.player.hit_dir.visible = false
			current_level.HUD.crosshair.visible = false
		_:
			if state >= 0 and state < Master.game_data.worlds.size():
				current_world_ID = state
				current_world = Master.game_data.worlds[current_world_ID]
				current_level_ID = 0
				level_switch(LEVEL_TRANSITION.NORMAL)
			else:
				assert(false, "Invalid state on overlay return. Bitch!")

func write_level_data(world : int, level : int, hide_score : bool = false):
	var current_level_data = Master.game_data.current_pthru.get_level(world, level)
	# !!! DANGER !!! PLAY-TESTER DATA FARMING DON'T TELL THEM !!! DANGER !!!
	if PthruLevelData.PLAYTEST_MODE:
		current_level_data.testing_wins.append(PthruLevelData.WinEntry.create(
			current_level.strokes,
			current_level.time_elapsed,
			current_level.level_bonus,
			current_level.final_score
		))
	#Data Comparison
	if hide_score:
		if 5 > current_level_data.rank:
			Master.game_data.current_pthru.total_prisms += 5 - current_level_data.rank
			current_level_data.rank = 5
	else:
		if current_level.final_score > current_level_data.best_score:
			Master.game_data.current_pthru.total_score += current_level.final_score - current_level_data.best_score
			current_level_data.best_score = current_level.final_score
		if current_level.time_elapsed < current_level_data.best_time:
			current_level_data.best_time = current_level.time_elapsed
		if current_level.HUD.rank_calc > current_level_data.rank:
			Master.game_data.current_pthru.total_prisms += current_level.HUD.rank_calc - current_level_data.rank
			current_level_data.rank = current_level.HUD.rank_calc
		if current_level_data.rank >= 5:
			for unlock in current_level.peak_unlocks:
				Master.current.award_unlock(unlock)
	if not test_mode:
		for u in Master.current.prism_count_unlocks:
			if Master.game_data.current_pthru.total_prisms >= Master.current.prism_count_unlocks[u]:
				Master.current.award_unlock(u)
		# check if world is peaked
		var world_data := Master.game_data.current_pthru.level_datas[current_world_ID]
		if world_data.levels.size() >= current_world.total_levels():
			var peaked := true
			for l in current_world.total_levels():
				if world_data.get_level(l).rank < 5:
					peaked = false
					break
			if peaked:
				for u in world_peak_unlocks:
					if world_peak_unlocks[u] == current_world_ID:
						Master.current.award_unlock(u)
		Master.game_data.current_pthru.save_to_file()
