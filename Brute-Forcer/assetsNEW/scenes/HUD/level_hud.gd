extends CanvasLayer
class_name LevelHUD

@export var level : Level

@onready var strokes := $Strokes as RichTextLabel
var strokes_modulate := 0.5
@onready var par := $Par/par as Label
@onready var time := $Timer/Time as Label
@onready var timeMil := $Timer/TimeMil as Label
@onready var levelB := $LevelB as Label
@onready var lvlName := $Name as Label
@onready var lvlAuthor := $Author as Label
@onready var nameAnim := $NameAnim as AnimationPlayer
@onready var resultsAnim := $ResultsAnim as AnimationPlayer
@onready var techBonusAnim := $TechBonusAnim as AnimationPlayer

@onready var tStrokes := $Results/Calculated/Strokes as Label
@onready var tStrokes2 := $Results/Calculated/Strokes2 as Label
@onready var tTime := $Results/Calculated/Time as Label
@onready var tTime2 := $Results/Calculated/Time2 as Label
@onready var tBonus := $Results/Calculated/Bonus as Label
@onready var fill := $Results/Fill as TextureProgressBar
var fill_prisms : Array[PrismVisual]
@onready var rank := $Results/Calculated/Rank as AnimatedSprite2D
@onready var final := $Results/Final as Label
@onready var next_rank = $Results/NextRank as Label

@onready var crosshair := $Crosshair as Crosshair

@onready var jumpscare := $Jumpscare as Sprite2D
@onready var horseJumpscare := $HorseJumpscare as Sprite2D
@onready var soundJumpscare := $Sounds/jumpscare as AudioStreamPlayer
@onready var soundHorseJumpscare := $Sounds/horse_jumpscare as AudioStreamPlayer
@onready var O_B := $OB as AnimatedSprite2D
@onready var backrooms := $Backrooms as Node2D
@onready var backrooms_char := $Backrooms/backrooms_char as Sprite2D

@onready var skipping := $skipping as AnimatedSprite2D
@onready var skipbar := $skipping/skipbar as TextureProgressBar
@onready var skiptext := $skipping/skiptext as Label

@onready var peak_thinker: Sprite2D = $PeakThinker

@onready var rank_sounds : Array[AudioStreamPlayer] = [
	$Sounds/uncanny_rank as AudioStreamPlayer, # uncanny
	$Sounds/atrocious_rank as AudioStreamPlayer, # atrocious
	$Sounds/stinky_rank as AudioStreamPlayer, # stinky
	$Sounds/ok_rank as AudioStreamPlayer, # ok
	$Sounds/swag_rank as AudioStreamPlayer, # swag
	$Sounds/peak_rank as AudioStreamPlayer, # peak
]

var scoreFill := 0
var rank_calc := 0
var already_hidden := false

func _ready():
	jumpscare.texture = Master.ghost_costume.graphic
	jumpscare.material = Master.ghost_costume.material
	soundJumpscare.stream = Master.ghost_costume.sound
	backrooms_char.texture = Master.costume.graphic
	backrooms_char.material = Master.costume.material
	if level == null and owner is Level:
		level = owner
	rank.visible = false
	jumpscare.visible = false
	crosshair.visible = false
	final.text = tr("GAME_ResultFinal").format({"score" : str(scoreFill)})
	
	for c in fill.get_children():
		fill_prisms.append(c as PrismVisual) 
	for i in range(1,6):
		fill_prisms[i-1].position.x = lerpf(0.0, 384.0, float(level.rank_reqs[i]) / level.rank_reqs[5])
	if level.hideScoring:
		hide_scoring()
	
	skipbar.max_value = level.SKIPCOUNT
	if level.unskippable:
		skiptext.text = tr("GAME_NotSkippingEndless" if level.mode == Level.MODES.ENDLESS else "GAME_NotSkipping")
	
	update_peak_thinker()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Click"):
		#crosshair.global_position = level.get_global_mouse_position() * (level.bounds / 256) + Vector2(384 + 128, 256)
		crosshair.global_position = level.get_global_mouse_position() * level.camera.zoom + Vector2(384 + 128, 256)
		crosshair.visible = true
	if Input.is_action_just_released("Click"):
		crosshair.visible = false
	
	if Input.is_action_pressed(&"Skip") and (level.level_active or level.lose):
		if level.unskippable:
			skipping.play(&"noskip")
		else:
			skipbar.value = level.skipcounter
			skipping.play(&"default")
		skipping.visible = true
	if Input.is_action_just_released(&"Skip"):
		skipping.visible = false
		skipping.stop()
	
	update_peak_thinker()

func hide_scoring() -> void:
	$Name.hide()
	$Author.hide()
	$LevelB.hide()
	$Timer/Time.hide()
	$Timer/TimeMil.hide()
	$Par.hide()
	$Results/Fill.hide()
	$Results/Final.hide()
	$Strokes.hide()

func update_peak_thinker() -> void:
	peak_thinker.visible = false
	if PThru.current != null:
		if PThru.current.peak_hunter:
			peak_thinker.visible = PThru.current.is_level_peaked(PThru.current.current_world_ID, PThru.current.current_level_ID)

func show_rank():
	if level.hideScoring:
		return
	final.text = tr("GAME_ResultFinal").format({"score" : str(level.final_score)})
	set_fill_value(level.final_score)
	# I mean when is it never gonna be true without crashing somewhere else haha
	if true:
		rank.play(str(rank_calc))
		rank_sounds[rank_calc].play()
	else:
		rank.play("_")
		get_node("Sounds/_").play()
	rank.visible = true
	if rank_calc != level.rank_reqs.size() - 1:
		next_rank.text = tr("GAME_ToNextRank").format({"number" : str(level.rank_reqs[rank_calc + 1] - level.final_score)})
		next_rank.visible = true

func fill_call(dur : float):
	fill_bar(0, level.final_score, dur)

func fill_bar(start : int, end : int, duration : float):
	var t : float
	var start_time := Time.get_ticks_msec()
	while t <= 1.0:
		var current_time := Time.get_ticks_msec()
		t = (current_time - start_time) / (duration * 1000.0)
		t = minf(1.0, (1 - pow(2, -8 * t)) / (1 - pow(2, -8)))
		scoreFill = lerpf(start, end, t)
		final.text = tr("GAME_ResultFinal").format({"score" : str(scoreFill)})
		set_fill_value(scoreFill)
		await get_tree().create_timer(get_physics_process_delta_time()).timeout

## Automatically calculates rank, and visualizes it with prisms as well.
func set_fill_value(score_amount : float) -> void:
	fill.value = score_amount
	var rank_checker := true
	while rank_checker and rank_calc != level.rank_reqs.size() - 1:
		if score_amount >= level.rank_reqs[rank_calc + 1]:
			rank_calc += 1
			fill_prisms[rank_calc - 1].collected = true
			$Sounds/collect_prism.play()
		else:
			rank_checker = false

func hide_results() -> void:
	if already_hidden: return
	already_hidden = true
	resultsAnim.play(&"ResultsSlideUp")

func _on_results_anim_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"ResultsSlideDown":
			if !level.hideScoring:
				resultsAnim.play("ResultsAppear")
		"ResultsAppear":
			show_rank()
		_:
			pass

func death(type : Level.DEATH_TYPES):
	match type:
		Level.DEATH_TYPES.O_B:
			O_B.play()
			O_B.visible = true
			#$Sounds/deathOB.play()
		Level.DEATH_TYPES.BACKROOMS:
			backrooms.visible = true
		Level.DEATH_TYPES.WALL_STUCK, Level.DEATH_TYPES.WATER:
			pass
		Level.DEATH_TYPES.HORSE:
			horseJumpscare.visible = true
			#soundHorseJumpscare.play()
		_:
			jumpscare.visible = true
			#soundJumpscare.play()
