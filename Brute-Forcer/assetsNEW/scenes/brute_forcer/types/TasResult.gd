class_name TasResult
extends Node

## The eval score for a lost TasResult
const LOSS_EVAL_SCORE = -99999999999999

enum SimulationResult {
	## Player did not win or lose and is ready for another shot
	READY,
	## Won the level
	WON,
	## Lost in the level
	LOST,
	## Something went wrong in simulating the level
	ERROR
}
## The LevelTas this is the result for.
var level_tas: LevelTas

## What kind of result this is.
var result: SimulationResult

## The amount of time (an int number of frames)
var time: int

## The number of strokes taken
var strokes: int

## The score as calculated by the game.
## If win, this is the final score.
## If ready, this is just the current level bonus
var score: int

## The error message, if the result is an error result
var error_message: String

## The evaluation score given by the function passed into the options
var eval_score: float = LOSS_EVAL_SCORE

## If this is a ready result that waited after becoming idle, this is how many frames
## the player was idle for before marking the result.
## If no wait, this is 0. If wait of 1 frame, this would be
var idle_delay: int

func is_lost():
	return result == SimulationResult.LOST
func is_won():
	return result == SimulationResult.WON
func is_error():
	return result == SimulationResult.ERROR
func is_ready():
	return result == SimulationResult.READY

func _to_string() -> String:
	match result:
		SimulationResult.WON:
			return "Won in %d frames with a score of %d in %d strokes. Evaluated score is: %f" % [time, score, strokes, eval_score]
		SimulationResult.READY:
			if idle_delay > 0:
				return "Ready after %d frames (%d frame wait) and %d strokes with level bonus of %d. Evaluated score is: %f" % [time, idle_delay, strokes, score, eval_score]
			return "Ready after %d frames and %d strokes with level bonus of %d. Evaluated score is: %f" % [time, strokes, score, eval_score]
		SimulationResult.LOST:
			return "Lost."
		SimulationResult.ERROR:
			return "Error: " + error_message
		_:
			return "Unknown."

func verbose() -> String:
	return _to_string() + "\nFrom Tas:\n" + level_tas._to_string()

func to_primitives() -> Dictionary:
	return {
		"level_tas": level_tas.to_primitives(),
		"result": result,
		"time": time,
		"strokes": strokes,
		"score": score,
		"error_message": error_message,
		"eval_score": FloatUtils.as_double_hex_string(eval_score),
		"idle_delay": idle_delay
	}

func to_json() -> String:
	return JSON.stringify(to_primitives(), "", true, true)

## Returns this tas result as a key string
func as_key_string() -> String:
	var key = level_tas.as_key_string()
	key += "\\" + IntUtils.as_hex_string(result)
	key += "\\" + IntUtils.as_hex_string(time)
	key += "\\" + IntUtils.as_hex_string(strokes)
	key += "\\" + IntUtils.as_hex_string(score)
	key += "\\" + error_message # better hope this doesn't have a backslash
	key += "\\" + FloatUtils.as_double_hex_string(eval_score)
	key += "\\" + IntUtils.as_hex_string(idle_delay)
	return key

## Creates a TasResult object from the given key string
static func from_key_string(key: String) -> TasResult:
	var parts := key.split("\\")
	var result = TasResult.new()
	result.level_tas = LevelTas.from_key_string(parts[0])
	result.result = IntUtils.from_hex_string(parts[1])
	result.time = IntUtils.from_hex_string(parts[2])
	result.strokes = IntUtils.from_hex_string(parts[3])
	result.score = IntUtils.from_hex_string(parts[4])
	result.error_message = parts[5]
	result.eval_score = FloatUtils.from_double_hex_string(parts[6])
	result.idle_delay = IntUtils.from_hex_string(parts[7])
	return result

static func from_dict(dict: Dictionary) -> TasResult:
	var raw_level_tas = dict.get("level_tas")
	if raw_level_tas == null or raw_level_tas is not Dictionary:
		print("Tas Result JSON level_tas was not valid object.")
		return null
	
	var parsed_level_tas := LevelTas.from_dict(raw_level_tas)
	if parsed_level_tas == null:
		return null
	
	var raw_result = dict.get("result")
	var raw_time = dict.get("time")
	var raw_strokes = dict.get("strokes")
	var raw_score = dict.get("score")
	var raw_error_message = dict.get("error_message")
	var raw_eval_score = dict.get("eval_score")
	var raw_idle_delay = dict.get("idle_delay")
	
	
	if raw_result == null or (raw_result is not float and raw_result is not int) or int(raw_result) < 0 or int(raw_result) >= SimulationResult.size():
		print("Tas Result JSON timeout_frames was not valid result enum val.")
		return null
	if raw_time == null or (raw_time is not float and raw_time is not int):
		print("Tas Result JSON time was not valid number.")
		return null
	if raw_strokes == null or (raw_strokes is not float and raw_strokes is not int):
		print("Tas Result JSON strokes was not valid number.")
		return null
	if raw_score == null or (raw_score is not float and raw_score is not int):
		print("Tas Result JSON score was not valid number.")
		return null
	if raw_error_message == null or raw_error_message is not String:
		print("Tas Result JSON error_message was not valid string.")
		return null
	if raw_eval_score == null or raw_eval_score is not String or is_nan(FloatUtils.from_double_hex_string(raw_eval_score)):
		print("Tas Result JSON score was not valid number.")
		return null
	if raw_idle_delay == null or (raw_idle_delay is not float and raw_idle_delay is not int):
		print("Tas Result JSON idle_delay was not valid number.")
		return null
	
	var newResult = TasResult.new()
	newResult.level_tas = parsed_level_tas
	newResult.result = raw_result
	newResult.time = raw_time
	newResult.strokes = raw_strokes
	newResult.score = raw_score
	newResult.error_message = raw_error_message
	newResult.eval_score = FloatUtils.from_double_hex_string(raw_eval_score)
	newResult.idle_delay = raw_idle_delay
	return newResult

static func from_json(json: String) -> TasResult:
	var parsed = JSON.parse_string(json)
	if parsed is not Dictionary:
		print("Tas Result JSON was not an object.")
		return null
	
	return from_dict(parsed)
	

static func error(level_tas: LevelTas, message: String) -> TasResult:
	var newResult = TasResult.new()
	newResult.level_tas = level_tas
	newResult.result = SimulationResult.ERROR
	newResult.error_message = message
	print(message)
	return newResult

static func lost(level_tas: LevelTas) -> TasResult:
	var newResult = TasResult.new()
	newResult.level_tas = level_tas
	newResult.result = SimulationResult.LOST
	return newResult

static func won(level_tas: LevelTas, time, score, strokes, eval_score) -> TasResult:
	var newResult = TasResult.new()
	newResult.level_tas = level_tas
	newResult.result = SimulationResult.WON
	newResult.time = time
	newResult.score = score
	newResult.strokes = strokes
	newResult.eval_score = eval_score
	return newResult

static func ready(level_tas: LevelTas, time, score, strokes, eval_score, idle_delay) -> TasResult:
	var newResult = TasResult.new()
	newResult.level_tas = level_tas
	newResult.result = SimulationResult.READY
	newResult.time = time
	newResult.score = score
	newResult.strokes = strokes
	newResult.eval_score = eval_score
	newResult.idle_delay = idle_delay
	return newResult
