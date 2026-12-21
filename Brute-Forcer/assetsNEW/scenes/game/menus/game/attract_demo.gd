extends GameScene
class_name AttractDemo

@export var demos : Array[AttractData]

var master : Master
var current_level : Level
var prev_demo : AttractData

var filtered_demos : Array[AttractData]

var demo_timer := 0
var demo_limit := 0

func _ready() -> void:
	var max_demo_world := maxi(1, Master.save_data.WORLDS_PROGRESS)
	filtered_demos = demos.filter(
		func(data: AttractData) -> bool:
			return data.world_ID <= max_demo_world
	)
	$AttractHUD/RichTextLabel.text = "[pulse]" + tr("MENU_Demo")
	$AttractHUD/RichTextLabel2.text = "[pulse]" + tr("MENU_DemoCaption")
	play_music.emit(Master.Music.NONE)
	master = get_parent()
	level_switch()

func _physics_process(delta: float) -> void:
	if demo_timer > demo_limit:
		demo_timer = 0
		demo_limit = 999999
		# comment out the 2 lines of code above this to enable a rare and funny bug lol
		# basically the bug would trigger level_switch twice which would summon mulitple levels at once
		# due to like lag and stuff which was really funny LOL
		# lots of love from mbx
		level_switch()
	else:
		demo_timer += 1
	if Input.is_action_just_pressed("Click"):
		switch.emit(Master.GameScenes.TITLE)

func level_switch():
	#Level Exit
	if current_level != null:
		master.thinker.visible = true
		current_level.queue_free()
	
	#Next
	demo_timer = 0
	var loaded_demo : AttractData = filtered_demos.pick_random()
	
	while(loaded_demo == prev_demo):
		loaded_demo = filtered_demos.pick_random()
	prev_demo = loaded_demo
	
	#loaded_demo = load("res://assetsNEW/scenes/game/levels/attract_data/attract3_12.tres")
	#uncommend this code to make it force one demo every time 
	
	demo_limit = loaded_demo.demo_time
	current_level = Master.game_data.worlds[loaded_demo.world_ID].get_level(loaded_demo.level_ID).instantiate()
	current_level.mode = Level.MODES.DEMO
	current_level.loaded_demo = loaded_demo
	if current_level.final_ghost_level:
		master.thinker.visible = false
	current_level.test_mode = false
	add_child.call_deferred(current_level)
	
