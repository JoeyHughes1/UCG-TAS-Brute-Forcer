@tool
extends Level
class_name BossLevel

@export var boss_goals : Node2D
@export var boss : HorseBoss

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	super()

func death(type : DEATH_TYPES, cause : Node2D = null):
	super(type, cause)
	boss.velocity = Vector2.ZERO
	boss.mode = boss.BOSS_MODES.LOSS
	for i in boss_goals.get_children():
		i.queue_free()

func win():
	level_active = false
	victory = true
	for i in uncannies.get_children():
		i.queue_free()
	if win_confetti != null:
		win_confetti.play()
		win_confetti.visible = true
	#Bonus calculate
	stroke_bonus = maxi(5000 + 500 * (par - strokes), 0)
	if strokes > 1:
		HUD.tStrokes.text = tr("GAME_Strokes").format({"stroke" : str(strokes)})
	else:
		HUD.tStrokes2.modulate = Color(0, 1, 1, 1)
		HUD.tStrokes.text = tr("GAME_ResultStrokes1") if (strokes == 1) else tr("GAME_ResultStrokes0")
	match (int(strokes > par) - int(strokes < par)):
		-1:
			HUD.tStrokes2.modulate = Color(0, 1, 0, 1)
			HUD.tStrokes2.text = str(par - strokes) + " Under Par!\nBonus: " + str(stroke_bonus)
		0:
			HUD.tStrokes2.modulate = Color(0, 1, 0, 1)
			HUD.tStrokes2.text = "Even With Par!\nBonus: " + str(stroke_bonus)
		1:
			HUD.tStrokes2.modulate = Color(1, 0.2, 0, 1)
			HUD.tStrokes2.text = str(strokes - par) + " Over Par...\nBonus: " + str(stroke_bonus)
	
	time_bonus = maxi(2500 - 100 * (time_elapsed - on_time), 0)
	HUD.tTime.text = tr("GAME_Time").format({"time" : Utils.format_seconds(time_elapsed)})
	if time_elapsed >= on_time:
		var tardy := int(time_elapsed - on_time)
		if tardy < 1 :
			##TODO: Should be yellow instead of red
			HUD.tTime2.modulate = Color(1, 0.2, 0, 1)
			HUD.tTime2.text ="Just Barely Late...\nBonus: " + str(time_bonus)
		else:
			HUD.tTime2.modulate = Color(1, 0.2, 0, 1)
			HUD.tTime2.text = str(tardy) + " Seconds Late...\nBonus: " + str(time_bonus)
	else:
		HUD.tTime2.modulate = Color(0, 1, 0, 1)
		HUD.tTime2.text = "On Time!\nBonus: " + str(time_bonus)
	
	HUD.tBonus.text = tr("GAME_LevelBonus").format({"bonus" : str(level_bonus)})
	final_score = stroke_bonus + time_bonus + level_bonus
	HUD.fill.max_value = rank_reqs[Ranks.PEAK]
	# HUD.fill.min_value = 0
	
	
	#Play animation
	HUD.resultsAnim.play("ResultsSlideDown")
