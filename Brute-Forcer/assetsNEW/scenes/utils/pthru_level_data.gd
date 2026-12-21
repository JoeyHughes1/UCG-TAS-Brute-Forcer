extends Resource
class_name PthruLevelData

const PLAYTEST_MODE := false
const TIME_INF_SERIALIZE := 1e+10

var best_score : int = 0
var best_time : float = INF
var rank : int = 0

var testing_wins: Array[WinEntry] = []


func to_dict() -> Dictionary:
	var dict = {
		"best_score": best_score,
		"best_time": (TIME_INF_SERIALIZE * 2.0) if best_time == INF else best_time,
		"rank": rank,
	}
	
	if PLAYTEST_MODE:
		var wins: Array[Dictionary] = []
		for w in testing_wins:
			wins.append(w.to_dict())
		dict.set("testing_wins", wins)
	
	return dict


static func from_dict(dict: Dictionary) -> PthruLevelData:
	var new = PthruLevelData.new()
	
	new.best_score = dict.get("best_score", new.best_score)
	new.best_time = dict.get("best_time", new.best_time)
	if new.best_time >= TIME_INF_SERIALIZE:
		new.best_time = INF
	new.rank = dict.get("rank", new.rank)
	
	if PLAYTEST_MODE:
		var wins = dict.get("testing_wins", [])
		for w in wins:
			new.testing_wins.append(WinEntry.from_dict(w))
	
	return new


class WinEntry:
	var strokes: int = 0
	var time: float = 0.0
	var level_bonus: int = 0
	var final_score: int = 0
	
	@warning_ignore("shadowed_variable")
	static func create(strokes: int, time: float, level_bonus: int, final_score: int) -> WinEntry:
		var new = WinEntry.new()
		new.strokes = strokes
		new.time = time
		new.level_bonus = level_bonus
		new.final_score = final_score
		return new
	
	func to_dict() -> Dictionary:
		return {
			"strokes": strokes,
			"time": time,
			"level_bonus": level_bonus,
			"final_score": final_score,
		}
	
	static func from_dict(dict: Dictionary) -> WinEntry:
		var new = WinEntry.new()
		
		new.strokes = dict.get("strokes", new.strokes)
		new.time = dict.get("time", new.time)
		new.level_bonus = dict.get("level_bonus", new.level_bonus)
		new.final_score = dict.get("final_score", new.final_score)
		
		return new
