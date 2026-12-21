extends Menu
class_name FinalResults

const BUFFER_TIME = 10
const CUTSCENE_ID := &"FinalResults"

@export var cutscene_over := false

var buffer := 0

@onready var animation := $AnimationPlayer as AnimationPlayer
@onready var prism_label := $FinalCount/PrismCount as Label

func _ready():
	$Canny1.texture = Master.costume.graphic
	$Canny1.material = Master.costume.material
	$Uncanny2.texture = Master.costume.graphic
	$Uncanny2.material = Master.costume.material
	$Uncanny1.texture = Master.ghost_costume.graphic
	$Uncanny1.material = Master.ghost_costume.material
	if Master.save_data.seen_cutscenes.has(CUTSCENE_ID):
		$SkipAlert.modulate.a = 0.0
		$SkipAlert.show()
		var tween := create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property($SkipAlert, ^"modulate:a", 1.0, 1.0)
		tween.tween_property($SkipAlert, ^"modulate:a", 0.0, 1.0)
	else:
		Master.save_data.seen_cutscenes.append(CUTSCENE_ID)
	Master.save_data.write_save()
	var prism_count = Master.game_data.current_pthru.total_prisms
	##TODO: Replace 565 with a dynamic count of levels in Game Data
	prism_label.text = str(prism_count) + " / " + "565"
	if prism_count >= 565:
		$FinalCount/ThanksText.text = tr("GAME_ThanksAlt").format({"number" : "U-R-NUMBER-1"})

func _physics_process(delta: float) -> void:
	if buffer > BUFFER_TIME and animation.current_animation == &"Part1" and Input.is_action_just_pressed(&"Pause"):
		animation.play(&"Part2")
	else:
		buffer += 1
	
	if animation.current_animation == &"Part1" and Input.is_action_pressed(&"RightClick"):
		animation.speed_scale = 4.0
		$Skipping.show()
		$SkipAlert.hide()
	else:
		animation.speed_scale = 1.0
		$Skipping.hide()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"Part1":
		animation.play(&"Part2")

func _on_ls_button_pressed() -> void:
	switch.emit(Master.GameScenes.PTHRU_MENU)
