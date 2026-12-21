extends GameScene
class_name Endless

var master : Master

const RADICAL_CHANCE := 1.0 / 100.0

var starting_level : PackedScene = load("uid://boo58tqrfi1s3")
var levels : Array[PackedScene] = [
	load("uid://c16lsht18njgy"),
	load("uid://c12mdyxq0jl8i"),
	load("uid://cdwkgsxfmwjrf"),
	load("uid://d04yh1tpuk4uj"),
	load("uid://de4lyp2ucv2jd"),
	load("uid://cmlh5k0igpeki"),
	load("uid://bkpn0mgnknue"),
	load("uid://dk5lijnch0s15"),
	load("uid://d3gvwquftl8b7")
]
var red_demon : PackedScene = load("uid://cehngxn2lr5nk")
var rad_demon : PackedScene = load("uid://cpreorgmfrobs")

var endless_HUD : EndlessHUD
@export var demon_jumpscare : AnimationPlayer
@onready var demon_caught := $Sounds/caught as AudioStreamPlayer
@onready var caught_rad_handed: AudioStreamPlayer = $Sounds/caughtRadHanded
@onready var sfx_mod : AudioStreamPlayer = $Sounds/modActive

## Key is the level at which the frequency changes, value is how often
## a modifier should happen.
@export var modifier_frequencies: Dictionary[int, int] = {}
@export var possible_mods: Array[String]

@export var skip_score_threshold: int
@export var score_per_extra_skip: int

## Dictionary of unlocks and the number of levels that must be completed
## to award them.
@export var level_beaten_unlocks: Dictionary[StringName, int] = {}

var mod_countdown : int
var mod_level_base := 0
var mod_minimum := 0
var mod_data : Modifiers

var current_level : Level

var total_time : float = 61.0

var timer_is_going : bool = true

var LEVEL_COUNT := levels.size()
var current_level_slot := 0
var rotations_done := 0
var skips := 3
var total_score := 0
@onready var score_til_skip = skip_score_threshold

var demon_active := false
var demon_radical := false
const DEMON_METER_MAX = 120.0
const DEMON_SUBTRACT_NORMAL = 30.0
const DEMON_SUBTRACT_ACTIVE = 5.0
var demon_meter : float = 120.0
var camOgPos : Vector2
var demonOg : bool = false
enum LEVEL_TRANSITION {
	NORMAL = 0,
	RESET = 1,
	SKIP = 2
}

func _ready() -> void:
	modifier_frequencies.sort()
	mod_countdown = modifier_frequencies[0]
	current_level_slot = 0
	for world in Master.game_data.worlds:
		if world.world_ID.to_int() <= 4:
			for j in range(0, world.total_levels() - 1):
				if (world.world_ID.to_int() == 3 and j == 17) or (world.world_ID.to_int() == 4 and j == 17):
					continue
				levels.append(world.get_level(j))
				LEVEL_COUNT += 1
	levels.shuffle()
	master = get_parent()
	master.menu_bg.visible = false
	endless_HUD = get_node("EndlessHUD")
	endless_HUD.tscore_text.text = "[wave] " + str(total_score) + " !"
	endless_HUD.skips_text.text = str(skips)
	endless_HUD.demon_bar.max_value = DEMON_METER_MAX
	mod_data = Modifiers.new()
	play_music.emit(Master.Music.ENDLESS)
	level_switch(LEVEL_TRANSITION.NORMAL)

func _exit_tree() -> void:
	master.update_mods(Modifiers.new())

func _process(delta: float) -> void:
	if timer_is_going:
		total_time -= delta
	endless_HUD.etime_text.text = "[shake rate=40.0 level=10 connected=1] " + Utils.format_seconds(total_time)
	if total_time <= 0:
		var entry = EndlessScore.new()
		entry.name = "PLAYER"
		entry.score = total_score
		entry.cleared = rotations_done * (LEVEL_COUNT + 1) + current_level_slot
		
		EndlessLose.score_entry = entry
		play_music.emit(Master.Music.NONE)
		overlay.emit(Master.GameScenes.ENDLESS_LOSE)
	elif total_time <= 10:
		if !$Sounds/hurry.playing:
			$Sounds/hurry.playing = true
		$Sounds/hurry.pitch_scale = 1.0 + 0.4 * (10.0 - total_time)
	else:
		$Sounds/hurry.playing = false
	
	if demon_meter < 0.0:
		if demon_active:
			demon_meter = 0.0
	else:
		if mod_data.mods["E-overheat"]:
			demon_meter -= delta
		else:
			demon_meter += delta
	if demon_meter > DEMON_METER_MAX:
		demon_meter = DEMON_METER_MAX
	endless_HUD.demon_bar.value = DEMON_METER_MAX - demon_meter
	endless_HUD.demon_glow.visible = demon_active
	
	$OverheatLayer.visible = mod_data.mods["E-overheat"]

func level_switch(trans_mode : LEVEL_TRANSITION):
	var add_time := true
	var change_mod := true
	#Level Exit
	if current_level != null:
		match trans_mode:
			LEVEL_TRANSITION.RESET:
				add_time = false
				change_mod = false
				if demon_active and demon_meter < DEMON_METER_MAX:
					demon_meter -= DEMON_SUBTRACT_ACTIVE
				else:
					demon_meter -= DEMON_SUBTRACT_NORMAL
			LEVEL_TRANSITION.SKIP:
				$Sounds/skip.play()
				$Sounds/pass.play()
				add_time = false
				skips -= 1
				endless_HUD.skips_text.text = str(skips)
				current_level_slot += 1
				if current_level_slot > levels.size():
					levels.shuffle()
					rotations_done += 1
					current_level_slot = 0
				endless_HUD.lcleared_text.text = str(rotations_done * (LEVEL_COUNT + 1) + current_level_slot)
			LEVEL_TRANSITION.NORMAL:
				$Sounds/pass.play()
				current_level_slot += 1
				if current_level_slot > levels.size():
					levels.shuffle()
					rotations_done += 1
					current_level_slot = 0
				endless_HUD.lcleared_text.text = str(rotations_done * (LEVEL_COUNT + 1) + current_level_slot)
				total_score += current_level.final_score
				score_til_skip -= current_level.final_score
				if score_til_skip <= 0:
					score_til_skip += score_per_extra_skip
					skips += 1
					endless_HUD.skips_text.text = str(skips)
					endless_HUD.extra_skip()
					$Sounds/extraSkip.play()
				endless_HUD.tscore_text.text = " [wave]" + str(total_score) + " !"
		for unlock in level_beaten_unlocks:
			if rotations_done * LEVEL_COUNT + current_level_slot >= level_beaten_unlocks[unlock]:
				Master.current.award_unlock(unlock)
		master.thinker.visible = true
		if add_time:
			total_time += current_level.on_time
		current_level.queue_free()
	else:
		add_time = false
	
	#Next
	if Master.current.current_song == null:
		if demon_active:
			if demon_radical:
				play_music.emit(Master.Music.RADICAL_DEMON)
			else:
				play_music.emit(Master.Music.ENDLESS_DEMON)
		else:
			play_music.emit(Master.Music.ENDLESS)
	if demon_meter <= 0.0 and !demon_active:
		demon_active = true
		endless_HUD.demon_bar.value = DEMON_METER_MAX
		endless_HUD.demon_glow.visible = true
		demon_radical = randf() <= RADICAL_CHANCE
	elif demon_meter >= DEMON_METER_MAX and demon_active:
		demon_active = false
		demonOg = false
		play_music.emit(Master.Music.ENDLESS)
	if current_level_slot > 0:
		current_level = levels[current_level_slot - 1].instantiate() as Level
	else:
		current_level = starting_level.instantiate() as Level
	var temp_level : Level
	if current_level_slot + 1 > levels.size():
		temp_level = starting_level.instantiate() as Level
		endless_HUD.nlevel_text.text = temp_level.ID
	else:
		temp_level = levels[current_level_slot].instantiate() as Level
		endless_HUD.nlevel_text.text = temp_level.ID
	current_level.mode = Level.MODES.ENDLESS
	if skips <= 0:
		current_level.unskippable = true
	if current_level.final_ghost_level:
		master.thinker.visible = false
	current_level.test_mode = false
	current_level.progress.connect(level_switch)
	current_level.pause.connect(pause_game)
	
	# modifiers stuff
	if change_mod:
		# create shuffled array of possible modifiers for this level
		mod_data = Modifiers.new()
		var mod_pool = possible_mods.filter(func(m): return m not in current_level.endless_blacklisted_mods)
		mod_pool.shuffle()
		
		# add base level of mods
		for _n in mod_minimum:
			if mod_pool.is_empty():
				break
			mod_data.mods[mod_pool.pop_back()] = true
		
		mod_countdown -= 1
		if mod_countdown <= 0:
			sfx_mod.play()
			var levels_beaten = rotations_done * LEVEL_COUNT + current_level_slot
			for l in modifier_frequencies:
				if levels_beaten - mod_level_base >= l:
					mod_countdown = modifier_frequencies[l]
					if mod_countdown == 1:
						mod_level_base = levels_beaten
						mod_minimum += 1
						mod_countdown = modifier_frequencies[0]
			# add a random modifier
			if not mod_pool.is_empty():
				mod_data.mods[mod_pool.pop_back()] = true
	current_level.mod_data = mod_data
	master.update_mods(mod_data)
	
	if mod_data.mods["E-pharaoh"]:
		var pit = preload("res://assetsNEW/scenes/objects/gimmicks/pharaoh's_pit.tscn").instantiate()
		pit.level = current_level
		current_level.add_child(pit)
	
	add_child.call_deferred(current_level)
	
	if demon_active:
		var demon := (rad_demon if demon_radical else red_demon).instantiate() as RedDemon
		demon.endless = self
		demon.level = current_level
		demon.target = current_level.player
		if demonOg == false:
			demonOg = true
			demon.intro = true
		await get_tree().process_frame
		var goal = get_tree().get_nodes_in_group(&"goal").pop_back() as Node2D
		if goal:
			demon.global_position = goal.global_position
		current_level.uncannies.add_child(demon)


func pause_game():
	play_music.emit(Master.Music.IGNORE, 0.75)
	overlay.emit(Master.GameScenes.PAUSE_MENU, 1)

func on_overlay_return(state : int = 0):
	play_music.emit(Master.Music.IGNORE, 1.0)
	match state:
		_:
			current_level.player.hit_dir.visible = false
			current_level.HUD.crosshair.visible = false
