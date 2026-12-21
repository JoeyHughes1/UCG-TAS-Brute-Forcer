class_name TasPlayer
extends Node

static var current: TasPlayer = null
func _enter_tree() -> void:
	current = self
func _exit_tree() -> void:
	if current == self:
		current = null

signal _tas_simulation_finished(result: TasResult)

enum PlaybackStatus {
	## Doing nothing. Waiting for a level to start or something.
	STANDBY,
	## Playback is occurring. We have a next shot to make and are waiting for the player to become idle to take it..
	WAITING_FOR_IDLE,
	## Playback is occurring. A shot is ready, and we are waiting out the configured delay before taking it.
	WAITING_FOR_DELAY,
	## Playback is occurring. Waiting for the player to finish in some way (win or lose), or become idle.
	WAITING_FOR_FINISH,
	## Playback has occurred, and now extra time is being waited before calling a result.
	WAITING_FOR_POST_FINISH_TIME
}

## Current status of the playback system
var _status := PlaybackStatus.STANDBY
## The current tas being simulated.
var _current_level_tas: LevelTas = null
## The reference to the current player in the current simulation
var _current_player: Player = null
## Reference to the current evaluation function 
var _current_eval_function: Callable = EvaluationFunctions.default_eval_func
## The options for the current simulation that were set
var _options: TasSimulationOptions = null

## Used when waiting for the delay. Is the count of frames since beginning to wait.
var _current_delay_frame_count := 0
## The index of the next shot that will be made in the simulation, when we can.
var _next_shot_index := 0
## The number of frames left in the post-finish countdown before finishing the simulation
var _post_finish_frames_left := 0
## If _options.result_is_best_within_wait is true, this is the current best Result from the current wait
var _best_wait_result: TasResult = null


func simulate_tas_in_process(level_tas: LevelTas, options: TasSimulationOptions = TasSimulationOptions.new()) -> TasResult:
	if level_tas == null or level_tas.shots.is_empty():
		return TasResult.error(_current_level_tas, "Level TAS is invalid.")
	if options == null:
		return TasResult.error(_current_level_tas, "Options was null.")
	if options.timeout_frames <= 0:
		return TasResult.error(_current_level_tas, "Timeout frames was non-positive.")
	
	_current_level_tas = level_tas
	_options = options
	_next_shot_index = 0
	# Without this await on process frame, desync issues arise.
	await get_tree().process_frame
	_enter_level(level_tas.level_id)
	await get_tree().physics_frame
	
	_current_player = Player.current
	var connect_result = _current_player.state_transition.connect(_on_player_state_transition)
	if connect_result != 0:
		Master.current.leave_scene()
		await get_tree().process_frame
		return TasResult.error(_current_level_tas, "Could not connect to the player state_transition.")
	
	_current_eval_function = EvaluationFunctions.func_for(level_tas.level_id)
	_status = PlaybackStatus.WAITING_FOR_IDLE
	var result = await _tas_simulation_finished
	return result

func simulate_batch_in_process(batch: Array[LevelTas], sim_options: TasSimulationOptions) -> Array[TasResult]:
	var results: Array[TasResult] = []
	results.resize(batch.size())
	
	print("About to simulate ", batch.size(), " tases in-process...")
	#var print_num = 10 if batch.size() < 2000 else 25
	#var print_every: int = maxi(batch.size()/print_num, 1)
	
	var idx := 0
	for tas in batch:
		var result = await simulate_tas_in_process(tas, sim_options)
		results[idx] = result
		idx += 1
		#if idx % print_every == 0:
			#print("Finished tas #", idx, "/", batch.size())
	
	print("Simulation batch finished!")
	return results

func _physics_process(delta: float) -> void:
	if _status == PlaybackStatus.STANDBY:
		return
	if _options.timeout_frames > 0 and _current_player.level.frames_elapsed > _options.timeout_frames:
		_finish_simulation_as_lost()
		return
	if _options.apply_is_instant_lose and Main.is_instant_lose(_current_player.level.strokes, _current_player.level, _current_player):
		_finish_simulation_as_lost()
		return
	if _status == PlaybackStatus.WAITING_FOR_DELAY:
		_current_delay_frame_count += 1
		var next_shot = _current_level_tas.shots[_next_shot_index]
		if _current_delay_frame_count >= next_shot.delay:
			_make_shot()
	elif _status == PlaybackStatus.WAITING_FOR_POST_FINISH_TIME:
		_post_finish_frames_left -= 1
		
		if _options.result_is_best_within_wait:
			var current_result = _current_ready_result(_options.wait_after_last_shot_frames - _post_finish_frames_left)
			if current_result.eval_score > _best_wait_result.eval_score:
				_best_wait_result = current_result
		
		if _post_finish_frames_left <= 0:
			if _options.result_is_best_within_wait:
				_finish_simulation(_best_wait_result)
				return
			_finish_simulation_as_ready()
			return

func _on_player_state_transition(new_state_name: String) -> void:
	if _status == PlaybackStatus.STANDBY:
		return
	match new_state_name:
		"PLose":
			if _status == PlaybackStatus.WAITING_FOR_POST_FINISH_TIME and _options.result_is_best_within_wait:
				_finish_simulation(_best_wait_result)
			else:
				_finish_simulation_as_lost()
		"PWin":
			_finish_simulation_as_win()
		"PWinFake":
			_finish_simulation_as_win()
		"PCustom": # When the horse dies it transitions player to PCustom
			# Horse wins do NOT take into account the time that the horse takes to wander off screen
			# For IL times this doesn't matter, but for full game times it does matter. If that becomes a concern,
			# this should be updated to include that time in the level result.
			# It can be calculated without simulating pretty easily.
			_finish_simulation_as_win()
		"PIdle":
			if _status == PlaybackStatus.WAITING_FOR_IDLE:
				var next_shot = _current_level_tas.shots[_next_shot_index]
				if next_shot.delay == 0:
					_make_shot()
				else:
					_status = PlaybackStatus.WAITING_FOR_DELAY
					_current_delay_frame_count = 0
			elif _status == PlaybackStatus.WAITING_FOR_FINISH:
				if _options.wait_after_last_shot_frames > 0:
					if _options.apply_ignore_wait_and_lose_if and Main.ignore_wait_and_lose_if(_current_player.level, _current_player):
						_finish_simulation_as_lost()
						return
					if _options.result_is_best_within_wait:
						_best_wait_result = _current_ready_result(0)
					
					_post_finish_frames_left = _options.wait_after_last_shot_frames
					_status = PlaybackStatus.WAITING_FOR_POST_FINISH_TIME
				else:
					_finish_simulation_as_ready()
		_:
			if _status == PlaybackStatus.WAITING_FOR_DELAY:
				_finish_simulation(TasResult.error(_current_level_tas, "Player transitioned to state other than idle/lose/win while waiting for delay: " + new_state_name))

func _make_shot():
	var next_shot = _current_level_tas.shots[_next_shot_index]
	var shot_success = await _current_player.make_shot(next_shot.vec())
	if not shot_success:
		_finish_simulation(TasResult.error(_current_level_tas, "Failed to make the shot at index: " + str(_next_shot_index)))
		return
	
	_next_shot_index += 1
	if _next_shot_index >= _current_level_tas.shots.size():
		_status = PlaybackStatus.WAITING_FOR_FINISH
	else:
		_status = PlaybackStatus.WAITING_FOR_IDLE

func _enter_level(level_id: String):
	Master.current.switch_scene(Master.GameScenes.PTHRU_MANAGER, _level_id_to_int_id(level_id))

## Converts the current level's string ID into the int id that PThru expects
func _level_id_to_int_id(level_id: String) -> int:
	# See PThru._ready for how these IDs work and are mapped back to levels
	
	var split_ID := level_id.split("-")
	
	# World P is world ID 6
	var world_int := split_ID[0].to_int() if split_ID[0] != "P" else 6
	
	# Minus 1 cause string ID numbering starts at level 1, and we want the index
	# which starts at 0
	var level_int := split_ID[1].to_int() - 1
	return world_int * 1000 + level_int

func _calculate_level_score(level: Level):
	var stroke_bonus = maxi(5000 + 500 * (level.par - level.strokes), 0)
	var time_bonus = maxi(2500 - 100 * ((level.frames_elapsed * (1.0/60)) - level.on_time), 0)
	var level_bonus = level.level_bonus
	return stroke_bonus + time_bonus + level_bonus

func _finish_simulation(result: TasResult):
	#print(result) # TEMP
	_go_on_standby()
	Master.current.leave_scene()
	# This HAS to be process frame. Not physics frame. Otherwise chuckles will
	# sometimes decide to change their position by 0.001 units sometimes on random frames
	# on subsequent playbacks. Somehow.
	# Yes this did in fact take me 2 hours to figure out why do you ask. Yes you are correct that it doesn't make any sense.
	# But it works! I guess!
	await get_tree().process_frame
	_tas_simulation_finished.emit(result)

func _finish_simulation_as_lost():
	_finish_simulation(TasResult.lost(_current_level_tas))

func _finish_simulation_as_win():
	if _next_shot_index < _current_level_tas.shots.size():
		print("Won a level without going through all the shots.")
	var strokes = _current_player.level.strokes
	var time = _current_player.level.frames_elapsed
	var score = _calculate_level_score(_current_player.level)
	var eval_score = _current_eval_function.call(true, time, strokes, _current_player.level, _current_player)
	_finish_simulation(TasResult.won(_current_level_tas, time, score, strokes, eval_score))

func _finish_simulation_as_ready():
	_finish_simulation(_current_ready_result())

func _current_ready_result(idle_delay = 0) -> TasResult:
	var strokes = _current_player.level.strokes
	var time = _current_player.level.frames_elapsed
	var level_bonus = _current_player.level.level_bonus
	var eval_score = _current_eval_function.call(false, time, strokes, _current_player.level, _current_player)
	return TasResult.ready(_current_level_tas, time, level_bonus, strokes, eval_score, idle_delay)

func _go_on_standby():
	_status = PlaybackStatus.STANDBY
