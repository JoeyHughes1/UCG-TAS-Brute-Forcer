## Options to be passed into a single tas simulation run.
class_name TasSimulationOptions
extends Node


## Number of frames after which the simulation is terminated and considered lost.
var timeout_frames: int = 7200 # 2 minutes

## How long to wait after becoming idle after the last shot before declaring a result. If this value is negative, then
## the simulation will wait up until the timeout_frames
var wait_after_last_shot_frames: int = 0:
	set(new_val):
		if new_val < 0:
			wait_after_last_shot_frames = timeout_frames
		elif new_val > timeout_frames:
			wait_after_last_shot_frames = timeout_frames
		else:
			wait_after_last_shot_frames = new_val


## If wait_after_last_shot_frames is > 0, then if this is true then the Main.ignore_wait_and_lose_if function,
## taking in the level and player, will be called when becoming idle after the last shot.
## If it returns true then the simulation loses immediately, instead of waiting out
## the set amount of frames.
var apply_ignore_wait_and_lose_if: bool = false

## If this is true, then every frame the Main.is_instant_lose will be called,
## taking the number of strokes and the level and player objects, and if it ever
## returns true, then the simulation is immediately finished as a loss.
var apply_is_instant_lose: bool = false

## If this is set to true and wait_after_last_shot_frames is > 0, then if the simulation does not win,
## the result returned is the result on the frame with the highest eval score within the wait, not always the result as the wait finishes.
## i.e. if the eval scores how close you are to the goal, and you set a high wait, the result will be the frame within that wait when you
## are closest to the goal. Even if after the full wait you lost.
var result_is_best_within_wait: bool = false

func to_primitives() -> Dictionary:
	return {
		"timeout_frames": timeout_frames,
		"wait_after_last_shot_frames": wait_after_last_shot_frames,
		"apply_ignore_wait_and_lose_if": apply_ignore_wait_and_lose_if,
		"apply_is_instant_lose": apply_is_instant_lose,
		"result_is_best_within_wait": result_is_best_within_wait
	}

func to_json() -> String:
	return JSON.stringify(to_primitives())

static func from_dict(dict: Dictionary) -> TasSimulationOptions:
	var raw_timeout_frames = dict.get("timeout_frames")
	var raw_wait = dict.get("wait_after_last_shot_frames")
	var raw_ignore_wait = dict.get("apply_ignore_wait_and_lose_if")
	var raw_instant_lose = dict.get("apply_is_instant_lose")
	var raw_result_is = dict.get("result_is_best_within_wait")
	
	if raw_timeout_frames == null or (raw_timeout_frames is not float and raw_timeout_frames is not int):
		print("Simulation Options JSON timeout_frames was not valid number.")
		return null
	if raw_wait == null or (raw_wait is not float and raw_wait is not int):
		print("Simulation Options JSON wait_after_last_shot_frames was not valid number.")
		return null
	if raw_ignore_wait == null or (raw_ignore_wait is not bool):
		print("Simulation Options JSON apply_ignore_wait_and_lose_if was not a valid bool.")
		return null
	if raw_instant_lose == null or (raw_instant_lose is not bool):
		print("Simulation Options JSON apply_is_instant_lose was not a valid bool.")
		return null
	if raw_result_is == null or (raw_result_is is not bool):
		print("Simulation Options JSON result_is_best_within_wait was not a valid bool.")
		return null
	
	var newOptions = TasSimulationOptions.new()
	newOptions.timeout_frames = raw_timeout_frames
	newOptions.wait_after_last_shot_frames = int(raw_wait)
	newOptions.apply_ignore_wait_and_lose_if = raw_ignore_wait
	newOptions.apply_is_instant_lose = raw_instant_lose
	newOptions.result_is_best_within_wait = raw_result_is
	return newOptions

static func from_json(json: String) -> TasSimulationOptions:
	var parsed = JSON.parse_string(json)
	if parsed is not Dictionary:
		print("Simulation Options JSON was not an object.")
		return null
	
	return from_dict(parsed)
