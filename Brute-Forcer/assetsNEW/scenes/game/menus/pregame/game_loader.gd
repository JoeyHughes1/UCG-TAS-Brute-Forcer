extends GameScene
class_name GameLoader

const LEVEL_PATH = "res://assetsNEW/scenes/game/levels/regular"

var progress := 0
var anim_mode := false

var thread_worlds : Thread = Thread.new()

func _ready() -> void:
	Utils.update_unlocked_skins()
	if Settings.load_settings():
		Master.current.restore_presents()
		on_overlay_return()
	#else:
		#overlay.emit(Master.GameScenes.START_CRACKTRO)

## Calls the function to load each world
func load_worlds(DIR : String, worlds_to_load : PackedStringArray, destination : Array[World]):
	# size worlds array to fit all
	Master.game_data.worlds.resize(worlds_to_load.size())
	for i in worlds_to_load.size():
		var new_world := World.new()
		var w_id := worlds_to_load[i]
		new_world.world_ID = w_id
		new_world.world_name = "GAME_World" + new_world.world_ID
		var path := DIR.path_join("w" + new_world.world_ID)
		if not PThru.test_mode:
			new_world.load_world(path)
		Master.game_data.worlds[i] = new_world
	# load game scenes
	await Master.current.load_scenes()
	return call_deferred("load_complete")

func dispatch_load_world(DIR : String, worlds_to_load : PackedStringArray, destination : Array[World], index : int):
	load_world(DIR, worlds_to_load[index], index)

##Initializes the world data.
##Loads all of the levels of the world into arrays, separating regular and bonus levels.
func load_world(DIR : String, W_ID : String, index : int, SCENE_EXT : String = ".tscn"):
	var new_world : World = World.new()
	new_world.world_ID = W_ID
	new_world.world_name = "GAME_World" + W_ID
	var dir_path := DIR + "/w" + W_ID
	var files := ResourceLoader.list_directory(dir_path)
	var bonus_directory : DirAccess = DirAccess.open(dir_path + "/bonus")
	var bonus_path := dir_path.path_join("bonus")
	if PThru.test_mode:
		for file in files:
			var t = false
			if file[2] == "0":
				t = true
			if t:
				if file.replace("0","") == PThru.test_levelname.replacen("-","_") +".tscn":
					PThru.test_level = load(dir_path.path_join(file)) 
					break
			else:
				if file == PThru.test_levelname.replacen("-","_") +".tscn":
					PThru.test_level = load(dir_path.path_join(file)) 
					break
	else:
		for file in files:
			if file.ends_with(SCENE_EXT):
				var level := load(dir_path.path_join(file)) as PackedScene
				var level_pos : int = file.split(".")[0].split("_")[1].to_int()
				## Checks if the level position already has an available slot.
				## If not, empty slots are made in the array until the level position is reached.
				if level_pos >= new_world.regular_levels.size():
					for i in (level_pos - 1) - new_world.regular_levels.size():
						new_world.regular_levels.append(null)
					new_world.regular_levels.append(level)
				else:
					new_world.regular_levels[level_pos - 1] = level
				progress += 1
	if bonus_directory != null:
		for file in ResourceLoader.list_directory(bonus_path):
				if file.ends_with(SCENE_EXT):
					var level := load(bonus_path.path_join(file)) as PackedScene
					## Adds a level under the assumption that it will be properly organized with 1 letter level ID's.
					new_world.bonus_levels.append(level)
					progress += 1
	
	## Once all the levels are added, the world is added to the world array.
	if index >= Master.game_data.worlds.size():
		for i in index - Master.game_data.worlds.size():
			Master.game_data.worlds.append(null)
		Master.game_data.worlds.append(new_world)
	else:
		Master.game_data.worlds[index] = new_world

## What gets called after the loading sequence is complete.
## Fades back to black and shows the "presenting" text, while setting the mode to the animation.
func load_complete():
	thread_worlds.wait_to_finish()
	BruteForcer.current.entrypoint()


## What kicks off the loading sequence.
## Fades in to the splash, then begins the world loading thread.
func on_overlay_return(state : int = 0):
	await get_tree().process_frame
	thread_worlds.start(load_worlds.bind(LEVEL_PATH, ["0", "1", "2", "3", "4", "5", "6"], Master.game_data.worlds))
