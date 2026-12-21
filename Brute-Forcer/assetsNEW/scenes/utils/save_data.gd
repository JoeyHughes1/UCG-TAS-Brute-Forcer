extends Resource
class_name SaveData

const SAVE_PATH := "user://save_data.ini"
const HIDDEN_UNLOCK_PREFIXES : Array[StringName] = [&"songs_"]

## The currency for unlockables in the game.
var play_points : int
## The current costume in use.
var current_costume : StringName = &"canny":
	set(value):
		current_costume = value
		Master.current.update_costume()
## The current skin set for the player (Canny).
var current_pskin : int = 0
## The current skin set for the enemy ghost (Uncanny).
var current_gskin : int = 1
## World Unlock Variables
var WORLDS_PROGRESS : int = -1
var QUEST_PROGRESS : int = 0

var quest_keys : Dictionary[StringName, bool] = {
	&"questkey_0" : false,
	&"questkey_1" : false,
	&"questkey_2" : false,
	&"questkey_3" : false,
	&"questkey_4" : false,
	&"questkey_5" : false,
	&"questkey_P" : false,
	&"questkey_E" : false,
}

## Cutscenes that have already been seen.
var seen_cutscenes: Array[StringName] = []

var art_slot : int = 0
var art1_costume : StringName = &"canny"
var art2_costume : StringName = &"uncanny"
var art3_costume : StringName = &"_blank"

## All of the playthroughs made on the save file.
var pthrus : Array[PthruData]

var pending_unlocks : Array[StringName] = []

var unlocks : Dictionary[StringName, bool] = {
	&"game_peak_hunter": false,#"Clear" W4 *
	
	&"mode_endless": false,#"Clear" W4 *
	&"mode_editor": false,#"Clear" W4 *
	
	&"mod_easy_mode": false,#Clear W0 *
	&"mod_hard_mode": false,#Clear W5 *
	&"mod_burst": false,#Peak 3-8 *
	&"mod_telekinesis": false,#150 endless levels *
	&"mod_buddy": false,#Clear WP *
	&"mod_parry": false,#Peak 2-16 *
	&"mod_jumpy": false,#Peak 2-10 *
	&"mod_dizzy": false,#Peak 4-6 *
	&"mod_missiles": false,#100 endless levels *
	&"mod_sticky": false,#50 endless levels *
	&"mod_god": false,#100% all unlocks *
	
	&"extra_catartist": false,#Peak W0 *
	&"minigame_bartbash": false,#Clear W3 *
	&"minigame_meowl": false,#Clear W1 *
	&"minigame_uncannydash": false,#Clear W2 *
	
	&"extra_costumes": false,#Clear W0 *
	&"extra_mystery_phone": false,#Clear W1 *
	&"extra_sound_test": false,#"Clear" W4 *
	
	&"costume__blank": true,
	&"costume_canny": true,
	&"costume_uncanny": true,
	&"costume_ms_canny": false,#Peak W1 *
	&"costume_retro": false,#Peak W2 *
	&"costume_dog": false,#Peak W3 *
	&"costume_veteran": false,#Peak W4 *
	&"costume_cannydigo": false,#Peak W5 *
	&"costume_rainbow": false,#Peak WP *
	&"costume_king": false,#Get all prisms *
	&"costume_catfish": false,#Beat endless highscore *
	&"costume_builder": false,#Peak Editor Example World *
	&"costume_nothing": false,#Solve basement *
	&"costume_copycat": false,#Unlock with Cat Artist *
	
	&"costume_arleling": false,#Get 500 prisms *
	&"costume_bingus": false,#Get 150 prisms *
	&"costume_minnie": false,#Get 200 prisms *
	&"costume_rudy": false,#Get 300 prisms *
	&"costume_chen": false,#Get 400 prisms *
	&"costume_pig": false,#Get 375 prisms *
	&"costume_ploobie": false,#Get 325 prisms *
	&"costume_robert": false,#Get 250 prisms *
	&"costume_swag": false,#Get 450 prisms *
	&"costume_true": false,#Get 525 prisms *
	&"costume_wires": false,#Get 100 prisms *
	
	&"songs_fields": false,#Clear W5 -
	&"songs_cosmic": false,#Clear WP -
}

## Last-used name for endless leaderboard.
var endless_last_used_name: String = ""
## Player's endless mode high scores.
var endless_scores: Array[EndlessScore] = []

static var _lock := _Lock.new()

func pthru_check():
	##TODO: Add the rest of the variables.
	for i in pthrus:
		if i.total_clicks == null:
			i.total_clicks = 0

func write_save() -> void:
	#_lock.lock()
	#_write_save_unsafe()
	#_lock.unlock()
	pass

func _write_save_unsafe() -> void:
	#if PThru.test_mode:
		#return
	#var conf := ConfigFile.new()
	### Writes data
	#conf.set_value("UCG", "play_points", play_points)
	#conf.set_value("UCG", "current_costume", current_costume)
	#conf.set_value("UCG", "current_pskin", current_pskin)
	#conf.set_value("UCG", "current_gskin", current_gskin)
	#conf.set_value("UCG", "WORLDS_PROGRESS", WORLDS_PROGRESS)
	#conf.set_value("UCG", "QUEST_PROGRESS", QUEST_PROGRESS)
	#for q in quest_keys:
		#conf.set_value("UCG", String(q), quest_keys[q])
	#conf.set_value("UCG", "seen_cutscenes", seen_cutscenes)
	#
	#conf.set_value("ART", "art_slot", art_slot)
	#conf.set_value("ART", "art1_costume", art1_costume)
	#conf.set_value("ART", "art2_costume", art2_costume)
	#conf.set_value("ART", "art3_costume", art3_costume)
	#
	#conf.set_value("UNLOCKS", "pending_unlocks", pending_unlocks)
	#for u in unlocks:
		#conf.set_value("UNLOCKS", String(u), unlocks[u])
	#
	#conf.set_value("ENDLESS", "last_used_name", endless_last_used_name)
	## sort endless mode scores from highest to lowest, then save top 10
	#endless_scores.sort_custom(func(a, b): return a.score > b.score)
	#for i in mini(endless_scores.size(), 10):
		#conf.set_value("ENDLESS", str(i) + "name", endless_scores[i].name)
		#conf.set_value("ENDLESS", str(i) + "score", endless_scores[i].score)
		#conf.set_value("ENDLESS", str(i) + "cleared", endless_scores[i].cleared)
	#
	#if Master.game_data.current_pthru:
		#Master.game_data.current_pthru.save_to_file()
	#
	### Attempts to save the file and throws an error if the operation fails.
	#var save := conf.save(SAVE_PATH)
	###TODO: Replace with the game taking you to a proper error screen.
	#if save != OK:
		#printerr("Save failed.")
	pass

func load_save() -> bool:
	#_lock.lock()
	#var result := _load_save_unsafe()
	#_lock.unlock()
	#return result
	return true

func _load_save_unsafe() -> bool:
	#if FileAccess.file_exists(SAVE_PATH):
		#var conf := ConfigFile.new()
		### Attempts to load the file and throws an error if the operation fails.
		#var load := conf.load(SAVE_PATH)
		###TODO: Replace with the game taking you to a proper error screen.
		#if load != OK:
			#printerr("Load failed.")
			#return false
		### Loads data
		#play_points = conf.get_value("UCG", "play_points", 0)
		#current_costume = conf.get_value("UCG", "current_costume", current_costume)
		#current_pskin = conf.get_value("UCG", "current_pskin", 0)
		#current_gskin = conf.get_value("UCG", "current_gskin", 0)
		#WORLDS_PROGRESS = conf.get_value("UCG", "WORLDS_PROGRESS", 0)
		#QUEST_PROGRESS = conf.get_value("UCG", "QUEST_PROGRESS", 0)
		#for q in quest_keys:
			#quest_keys[q] = conf.get_value("UCG", String(q), quest_keys[q])
		#seen_cutscenes = Array(
			#conf.get_value("UCG", "seen_cutscenes", []),
			#TYPE_STRING_NAME, &"", null
		#)
		#
		#art_slot = conf.get_value("ART", "art_slot", art_slot)
		#art1_costume = conf.get_value("ART", "art1_costume", art1_costume)
		#art2_costume = conf.get_value("ART", "art2_costume", art2_costume)
		#art3_costume = conf.get_value("ART", "art3_costume", art3_costume)
		#Utils.update_copycat()
		#
		#pending_unlocks = Array(
			#conf.get_value("UNLOCKS", "pending_unlocks", []),
			#TYPE_STRING_NAME, &"", null
		#)
		#for u in unlocks:
			#unlocks[u] = conf.get_value("UNLOCKS", String(u), unlocks[u])
		#unlocks[&"costume__blank"] = true
		#
		#endless_last_used_name = conf.get_value("ENDLESS", "last_used_name", "")
		#for i in 10:
			#if not conf.has_section_key("ENDLESS", str(i) + "name"):
				#break
			#var entry = EndlessScore.new()
			#entry.name = conf.get_value("ENDLESS", str(i) + "name", "")
			#entry.score = conf.get_value("ENDLESS", str(i) + "score", 0)
			#entry.cleared = conf.get_value("ENDLESS", str(i) + "cleared", 0)
			#var dupe := false
			#for s in endless_scores:
				#if s.name == entry.name and s.score == entry.score and s.cleared == entry.cleared:
					#dupe = true
					#break
			#if not dupe:
				#endless_scores.append(entry)
		#
		#pthrus = []
		#DirAccess.make_dir_recursive_absolute(PthruData.PTHRUS_DIR)
		#var files = DirAccess.get_files_at(PthruData.PTHRUS_DIR)
		#files.reverse()
		#for file in files:
			#if not file.ends_with(".json"):
				#continue
			#
			#var path = PthruData.PTHRUS_DIR.path_join(file)
			#var data = PthruData.load_from_file(path)
			#if data:
				#pthrus.append(data)
		#
		#pthru_check()
		#for i in pthrus:
			#i.modifier_check()
		#return true
	#return false
	return true


class _Lock:
	signal unlocked()
	
	var locked: bool = false
	
	func lock() -> void:
		while locked:
			await unlocked
		locked = true
	
	func unlock() -> void:
		locked = false
		unlocked.emit()
