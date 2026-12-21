@tool
extends Node2D
class_name Level

var test_mode := true

enum MODES {
	NORMAL,
	ENDLESS,
	DEMO
}

enum DEATH_TYPES {
	NORMAL = 0,
	O_B = 1,
	BACKROOMS = 2,
	WALL_STUCK = 3,
	HORSE = 4,
	WATER = 5
}

signal tv_thought
signal pause
signal progress

const OB_RADIUS = 24

#w5 stuff
@export var hideScoring : bool = false

##Level ID is a string!
@export var ID : String
@export var lvl_author : String
@export var music : Master.Music
##Determines how large the level is, from the center (0, 0).
@export var bounds := 256:
	set(value):
		bounds = value
		queue_redraw()
@export var level_shade : Color = Color(1, 1, 1, 1)
@export var always_O_B : bool = false
@export var never_O_B : bool = false
@export var mirror_level : bool = false
@export var final_ghost_level : bool = false
@export var metronome_level : bool = false
@export var unskippable : bool = false
@export var resets_to_remind : int = 20

@export var par : int
@export var on_time : float

enum Ranks {UNCANNY, ATROCIOUS, STINKY, OK, SWAG, PEAK, RANK_COUNT}
##Starts from worst rank and goes up. There is an entry for each rank.
@export var rank_reqs : Array[int] = [
	0, # uncanny
	1, # atrocious
	4500, # stinky
	5500, # ok
	6000, # swag
	7500, # peak
]

## If [code]true[/code], the level's unlocks will be granted even if it is skipped.
@export var unlock_on_skip: bool = false

## Unlocks that should be granted for completing this level.
@export var unlocks : Array[StringName] = []

## Unlocks that should be granted for peaking this level.
@export var peak_unlocks : Array[StringName] = []

## Modifiers that can not appear in this level in endless mode.
@export var endless_blacklisted_mods: Array[String] = []

@export var results_no_progress : bool = false

@export var HUD : LevelHUD
@export var camera : Camera2D
@export var player : Player
@export var uncannies : Node2D
@export var switch_tiles : Array[TileMapLayer]
@export var win_confetti : AnimatedSprite2D

var mode : MODES = MODES.NORMAL
var loaded_demo : AttractData

var level_active := false
var victory := false
var lose := false

var mod_data : Modifiers = Modifiers.new()

const SKIPCOUNT = 30
var skipcounter := 0

var dblock_multiplier := 0
var coin_multiplier := 0
var switchState := 0
signal switched

var strokes := 0:
	set(new_value):
		if strokes > par and HUD.strokes_modulate > 0:
			HUD.strokes_modulate = 0.5 - 0.05 * (strokes - par)
		HUD.strokes.text = "[rainbow freq=" + str(HUD.strokes_modulate) + " sat=" + str(HUD.strokes_modulate) + " val=1.0]" + tr("GAME_Strokes").format({"stroke" : str(new_value)})
		strokes = new_value
var time_elapsed := 0.0

var frames_elapsed := 0

var stroke_bonus := 0
var time_bonus := 0
var level_bonus := 0:
	set(new_value):
		HUD.levelB.text = tr("GAME_LevelBonus").format({"bonus" : str(new_value)})
		level_bonus = new_value

var final_score := 0

const MAX_BORTS = 30
var BORT := preload("uid://bukgtrpy8jinv")
var borts := 0
const BORT_TIME = 120
var bort_timer := BORT_TIME

func _ready():
	if Engine.is_editor_hint():
		return
	if test_mode:
		get_tree().change_scene_to_file("res://assetsNEW/scenes/master.tscn")
		PThru.test_mode = true
		PThru.test_levelname = name
		PThru.test_level = load(scene_file_path)
		return
	#process_mode = PROCESS_MODE_PAUSABLE
	if mode == MODES.NORMAL:
		LevelSelect.current_play_world = PThru.current.current_world_ID
		LevelSelect.current_play_level = PThru.current.current_level_ID
	
	HUD.visible = true
	switch()
	camera.zoom = Vector2(256.0 / bounds, 256.0 / bounds)
	if mirror_level:
		camera.zoom.x = -camera.zoom.x
	camera.position.x = -128 / camera.zoom.x
	var level_name = tr("GAME_Level" + ID)
	HUD.lvlName.text = ID + ": " + "" + level_name
	HUD.lvlAuthor.text = "Level by: " + lvl_author
	HUD.nameAnim.play("stagenameslide")
	HUD.strokes.text = "[rainbow freq=" + str(HUD.strokes_modulate) + " sat=" + str(HUD.strokes_modulate) + " val=1.0]" + tr("GAME_Strokes").format({"stroke" : str(strokes)})
	HUD.levelB.text = tr("GAME_LevelBonus").format({"bonus" : str(level_bonus)})
	if win_confetti != null:
		win_confetti.visible = false
		win_confetti.scale = Vector2(bounds / 256.0, bounds / 256.0)
	HUD.par.text = str(par)
	if mode == MODES.NORMAL and !test_mode and mod_data.mods["buddy"]:
		var buddy = load("uid://cmcwv7k1ov0ln").instantiate() as LittleBuddy
		buddy.player = player
		buddy.global_position = player.global_position
		add_child(buddy)
	if (mode == MODES.NORMAL or mode == MODES.ENDLESS) and !test_mode and mod_data.mods["missiles"]:
		var attacker := load("uid://qk5gw874w6vh").instantiate() as MissileAttacker
		attacker.level = self
		attacker.player = player
		attacker.global_position = player.global_position
		add_child(attacker)
	if (mode == MODES.NORMAL or mode == MODES.ENDLESS) and !test_mode and mod_data.mods["E-bort"]:
		for i in 25:
			bort_spawn()
	if (mode == MODES.NORMAL or mode == MODES.ENDLESS) and !test_mode and mod_data.mods["E-bees"]:
		for i in 20:
			var bee := load("uid://dle0ue7p82122").instantiate() as Bee
			#TODO: Get viewport instead of hardcoding values
			bee.global_position = Vector2(randf_range(0, 768), randf_range(0, 512))
			HUD.add_child(bee)
			if i == 0:
				bee.buzz()
	if !test_mode:
		pass
	if PThru.current != null:
		if PThru.current.current_world_ID < Master.game_data.current_pthru.furthest_world_ID:
			return
		if PThru.current.current_level_ID == Master.game_data.current_pthru.furthest_level_ID:
			if !unskippable and PThru.current.times_reset == resets_to_remind:
				#player.say("GAME_SkipRemind")
				pass

func _physics_process(delta):
	if Engine.is_editor_hint():
		return
	
	if level_active:
		frames_elapsed += 1
	
	if (mode == MODES.NORMAL) and !test_mode and mod_data.mods["god"] and Input.is_action_just_pressed(&"Teleport"):
		player.global_position = get_global_mouse_position()
	
	if mode != MODES.DEMO and Input.is_action_just_pressed(&"Click"):
		if lose:
			progress.emit(PThru.LEVEL_TRANSITION.RESET)
		elif mode == MODES.NORMAL and !level_active and victory:
			match HUD.resultsAnim.current_animation:
				"ResultsSlideDown":
					if !hideScoring:
						HUD.resultsAnim.play("ResultsAppear")
				"ResultsAppear":
					if !hideScoring:
						HUD.resultsAnim.play("ResultsRank")
				"":
					if results_no_progress:
						HUD.hide_scoring()
						HUD.hide_results()
						progress.emit(PThru.LEVEL_TRANSITION.GOLDEN_TEE)
						return
					if PThru.current != null:
						if PThru.current.peak_hunter and HUD.rank_calc != 5 and not hideScoring:
							progress.emit(PThru.LEVEL_TRANSITION.WIN_RESET)
						else:
							progress.emit(PThru.LEVEL_TRANSITION.NORMAL)
					else:
							progress.emit(PThru.LEVEL_TRANSITION.NORMAL)
	
	if mode != MODES.DEMO and Input.is_action_just_pressed(&"Restart"):
		if mode == MODES.NORMAL and victory:
			progress.emit(PThru.LEVEL_TRANSITION.WIN_RESET)
		elif level_active or lose:
			progress.emit(PThru.LEVEL_TRANSITION.RESET)

	if mode != MODES.DEMO and level_active and Input.is_action_just_pressed(&"Pause"):
		pause.emit()
	
	if mode != MODES.DEMO and (level_active or lose) and !unskippable:
		if Input.is_action_pressed(&"Skip"):
			skipcounter += 1
			if skipcounter > SKIPCOUNT:
				progress.emit(PThru.LEVEL_TRANSITION.SKIP)
		else:
			skipcounter = 0
	if !never_O_B:
		if level_active and max(abs(player.global_position.x), abs(player.global_position.y)) > (bounds + OB_RADIUS):
			if player.state == player.get_node("States/PJump") or always_O_B or player.jump_death_buffer > 0:
				death(DEATH_TYPES.O_B)
			else:
				death(DEATH_TYPES.BACKROOMS)
	
	#if (mode == MODES.NORMAL or mode == MODES.ENDLESS) and !test_mode and mod_data.mods["E-bort"]:
		#if bort_timer > 0:
			#bort_timer -= 1
		#else:
			#bort_spawn()
			#bort_timer = BORT_TIME


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(-bounds, -bounds, bounds * 2, bounds * 2), Color.TOMATO, false, 4.0)


func switch():
	for i in switch_tiles.size():
		switch_tiles[i].enabled = (i == switchState)
	switched.emit()

func death(type : DEATH_TYPES, cause : Node2D = null):
	level_active = false
	lose = true
	player.transition_to("PLose", int(type == DEATH_TYPES.O_B))
	HUD.death(type)
	player.sprite.visible = false
	match type:
		DEATH_TYPES.WALL_STUCK:
			player.wall_explosion.play()
			player.wall_explosion.visible = true
			player.sfxWallDeath.play()
		DEATH_TYPES.WATER:
			player.sfxWaterDeath.play()
		DEATH_TYPES.BACKROOMS:
			if !test_mode:
				get_parent().play_music.emit(Master.Music.NONE, 1.0)
				pass
		_:
			if cause != null:
				HUD.jumpscare.modulate = cause.modulate

func export_data():
	var data = LevelData.new()
	data.level_ID = ID
	data.highscore = final_score
	data.besttime = time_elapsed
	#TODO: Add rank exporting
	return data

func win():
	level_active = false
	victory = true
	if uncannies != null:
		for i in uncannies.get_children():
			i.queue_free()
	else:
		for i in get_children():
			if i is Ghost:
				i.queue_free()
	player.transition_to("PWin")
	#HUD.skipping.visible = false
	#if win_confetti != null:
		#win_confetti.play()
		#win_confetti.visible = true
	#Bonus calculate
	if mode != MODES.DEMO:
		stroke_bonus = maxi(5000 + 500 * (par - strokes), 0)
		#if strokes > 1:
			#HUD.tStrokes.text = tr("GAME_Strokes").format({"stroke" : str(strokes)})
		#else:
			#HUD.tStrokes2.modulate = Color(0, 1, 1, 1)
			#HUD.tStrokes.text = tr("GAME_ResultStrokes1") if (strokes == 1) else tr("GAME_ResultStrokes0")
		#match (int(strokes > par) - int(strokes < par)):
			#-1:
				#HUD.tStrokes2.modulate = Color(0, 1, 0, 1)
				#HUD.tStrokes2.text = tr("GAME_ResultStrokesBelow4+").format({"stroke" : str(par - strokes)}) + "\n" + tr("GAME_ResultBonus").format({"bonus" : str(stroke_bonus)})
			#0:
				#HUD.tStrokes2.modulate = Color(0, 1, 0, 1)
				#HUD.tStrokes2.text = tr("GAME_ResultStrokesEven") + "\n" + tr("GAME_ResultBonus").format({"bonus" : str(stroke_bonus)})
			#1:
				#HUD.tStrokes2.modulate = Color(1, 0.2, 0, 1)
				#HUD.tStrokes2.text = tr("GAME_ResultStrokesAbove4+").format({"stroke" : str(strokes - par)}) + "\n" + tr("GAME_ResultBonus").format({"bonus" : str(stroke_bonus)})
		time_elapsed = frames_elapsed * (1.0/60)
		time_bonus = maxi(2500 - 100 * (time_elapsed - on_time), 0)
		#HUD.tTime.text = tr("GAME_Time").format({"time" : Utils.format_seconds(time_elapsed) + Utils.format_seconds_mil(time_elapsed)})
		#if time_elapsed >= on_time:
			#var tardy := int(time_elapsed - on_time)
			#if tardy < 1 :
				#HUD.tTime2.modulate = Color.YELLOW
				#HUD.tTime2.text = tr("GAME_ResultBarelyLate") + "\n" + tr("GAME_ResultBonus").format({"bonus" : str(time_bonus)})
			#else:
				#HUD.tTime2.modulate = Color(1, 0.2, 0, 1)
				#HUD.tTime2.text = tr("GAME_ResultLate").format({"sec" : str(tardy)}) + "\n" + tr("GAME_ResultBonus").format({"bonus" : str(time_bonus)})
		#else:
			#HUD.tTime2.modulate = Color(0, 1, 0, 1)
			#HUD.tTime2.text = tr("GAME_ResultOnTime") + "\n" + tr("GAME_ResultBonus").format({"bonus" : str(time_bonus)})
		
		#HUD.tBonus.text = tr("GAME_LevelBonus").format({"bonus" : str(level_bonus)})
		final_score = stroke_bonus + time_bonus + level_bonus
		#HUD.fill.max_value = rank_reqs[Ranks.PEAK]
		# HUD.fill.min_value = 0
		
		
		#Play animation
		#if mode == MODES.NORMAL:
			#HUD.resultsAnim.play("ResultsSlideDown")
		#elif mode == MODES.ENDLESS:
			#progress.emit(Endless.LEVEL_TRANSITION.NORMAL)
		#else:
			#pass
	#else:
		#HUD.get_node("Sounds/win").play()

func bort_spawn():
	var newBort := BORT.instantiate() as Bart
	var speed = randi_range(100, 700)
	newBort.velocity = speed * (Vector2.from_angle(randf_range(0.261, 1.309) + randi_range(0, 3) * PI * 0.5))
	newBort.global_position = Vector2(randi_range(320, 704), randi_range(64, 448))
	newBort.die.connect(bort_kill)
	HUD.add_child(newBort)
	borts += 1

func bort_kill():
	level_bonus += 100
	borts -= 1


# Brute-forcer added helpers
func key_door_is_hit(path: String) -> bool:
	var door = get_node_or_null(path)
	if door == null:
		return true
	
	if door is not KeyDoor:
		print("Tried to get a key door but was something else.")
		return false
	
	return door.is_hit

func block_is_hit(path: String):
	var block = get_node_or_null(path)
	if block == null:
		return true
	
	if block is not Block:
		print("Tried to get a block but was something else.")
		return false
	
	return block.is_hit

func any_block_is_hit(paths: Array) -> bool:
	return paths.any(block_is_hit)

func any_key_door_is_hit(paths: Array) -> bool:
	return paths.any(key_door_is_hit)

func key_is_collected(path: String) -> bool:
	var key = get_node_or_null(path)
	if key == null:
		return true
	
	if key is not Key:
		print("Tried to get a key but was something else.")
		return false
	
	return is_instance_valid(key.player) and player.has_keys.find(key) != -1

func is_collectible_collected(path: String) -> bool:
	var collectible = get_node_or_null(path)
	if collectible == null:
		return true
	
	return collectible.is_collected

func all_collectibles_collected(paths: Array) -> bool:
	return paths.all(is_collectible_collected)

func num_collectibles_collected(paths: Array) -> int:
	return paths.filter(is_collectible_collected).size()

func any_collectibles_collected(paths: Array) -> bool:
	return paths.any(is_collectible_collected)

var goal: Goal:
	get:
		return get_node("Goal")

func pos_of(path: String) -> Vector2:
	var thing = get_node_or_null(path)
	if thing is not Node2D:
		print("Tried to get the position of something that wasn't Node2D.")
		return Vector2(-99999, -99999)
	
	return (thing as Node2D).global_position

## Distance between two nodes in the level
func dist_between(path_a: String, path_b: String) -> float:
	var pos_a = pos_of(path_a)
	var pos_b = pos_of(path_b)
	return (pos_a - pos_b).length()

## Gets the dog in the level at the given path
func get_dog(path: String) -> Dog:
	var dog = get_node_or_null(path)
	if dog == null:
		print("Attempted to get dog that doesn't exist: ", path)
		return null
	if dog is not Dog:
		print("Attempted to get dog, but it wasn't a dog: ", path)
		return null
	return (dog as Dog)

## If the switch tiles showing now are the green ones
func is_green() -> bool:
	return switchState == 0
## If the switch tiles showing now are the red ones
func is_red() -> bool:
	return switchState == 1
## If the switch tiles showing now are the blue ones
func is_blue() -> bool:
	return switchState == 2
## If the switch tiles showing now are the yellow ones
func is_yellow() -> bool:
	return switchState == 3

## Gets the dog goal at the given path
func get_dog_goal(path: String) -> DogGoal:
	var goal = get_node_or_null(path)
	if goal == null:
		print("Attempted to get dog goal that doesn't exist: ", path)
		return null
	if goal is not DogGoal:
		print("Attempted to get dog goal, but it wasn't a dog goal: ", path)
		return null
	return goal

## Returns whether the dog goal at the given path is taken (a dog has entered it)
func dog_goal_hit(path: String) -> bool:
	var goal := get_dog_goal(path)
	if goal == null:
		return false
	
	return goal.taken

## Gets a reference to the HorseBoss node in this level
func get_horse() -> HorseBoss:
	var horse = get_node_or_null("HorseBoss")
	if horse == null:
		print("Tried to get horse but there was no HorseBoss.")
	return horse

## Gets the horse's current health
func horse_health() -> int:
	var horse = get_horse()
	if horse == null:
		return -1
	return horse.health

## Gets the horse's max health (what it starts the level at)
func horse_max_health() -> int:
	var meter = get_node_or_null("LevelHUD/HorseMeter")
	if meter == null:
		print("Tried to get horse meter to see horse max health but there was no LevelHUD/HorseMeter.")
		return -1
	return meter.health_bar.max_value

## Gets the number of golf balls that have been sent towards the horse boss
func golf_balls_sent() -> int:
	var sent_and_hit: int = horse_max_health() - horse_health()
	var horse_goals_container = get_node_or_null("HorseGoals")
	if horse_goals_container == null:
		print("Tried to get HorseGoals node but was not found. Can't calculate golf_balls_sent.")
		return -1
	
	var sent_but_not_yet_hit: int = 0
	for node in horse_goals_container.get_children():
		var goal := node as HorseGoal
		if goal != null and goal.is_sent_but_not_yet_hit:
			sent_but_not_yet_hit += 1
	return sent_and_hit + sent_but_not_yet_hit

## Gets all the unsent (but not necessarily active) golf balls left in the level
func get_unsent_golf_balls() -> Array[HorseGoal]:
	var horse_goals_container = get_node_or_null("HorseGoals")
	if horse_goals_container == null:
		print("Tried to get HorseGoals node but was not found.")
		return []
	
	var balls: Array[HorseGoal] = []
	
	for node in horse_goals_container.get_children():
		var goal := node as HorseGoal
		if goal != null and not goal.charging:
			balls.append(goal)
	
	return balls

## Gets all the golf balls that are active and unsent
func get_active_unsent_golf_balls() -> Array[HorseGoal]:
	var balls = get_unsent_golf_balls()
	return balls.filter(func(ball): return ball.active)

## Whether or not the given golf ball (at the path) has been sent to the horse
## or has already hit the horse
func golf_ball_is_sent(path: String) -> bool:
	var ball = get_node_or_null(path)
	if ball == null:
		# Assume that it has already hit and been freed
		return true
		
	if ball is not HorseGoal:
		print("Tried to get golf ball at %s but was not HorseGoal." % path)
		return false
	
	return (ball as HorseGoal).charging

func all_golf_balls_sent(paths: Array) -> bool:
	return paths.all(golf_ball_is_sent)

func any_golf_balls_sent(paths: Array) -> bool:
	return paths.any(golf_ball_is_sent)
