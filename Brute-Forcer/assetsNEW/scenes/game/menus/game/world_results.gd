extends Menu
class_name WorldResults

enum MODULATES {
	NONE,
	DARK,
	FLASH
}

@onready var map_graphic := $MoveObjects/Map as Node2D

const ANIM_BUFFER_TIME = 30

var world : int
var cutscene : StringName
var seen_cutscene := false
var world_sprite : Sprite2D
var world_modulating : MODULATES = MODULATES.NONE

var screen := 0
var anim_buffer := 0

var clear_song : AudioStreamPlayer


@onready var back_gradient: Sprite2D = $MoveObjects/gradient
@onready var front_gradient: Sprite2D = $MoveObjects/Buttons/gradient


func _ready():
	world = state % 1000
	cutscene = "ToW" + str(world + 1)
	seen_cutscene = Master.save_data.seen_cutscenes.has(cutscene)
	if seen_cutscene:
		$SkipAlert.modulate.a = 0.0
		$SkipAlert.show()
		var tween := create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property($SkipAlert, ^"modulate:a", 1.0, 1.0)
		tween.tween_property($SkipAlert, ^"modulate:a", 0.0, 1.0)
	else:
		Master.save_data.seen_cutscenes.append(cutscene)
	Master.save_data.WORLDS_PROGRESS = maxi(world, Master.save_data.WORLDS_PROGRESS)
	Master.save_data.write_save()
	for i : Sprite2D in map_graphic.get_children():
		var world_num := int(i.name.get_slice("-", 1))
		if world_num <= Master.game_data.current_pthru.furthest_world_ID:
			i.modulate = Color(1, 1, 1, 1)
		else:
			i.modulate = Color(0, 0, 0, 1)
		if world_num == world + 1:
			world_sprite = i
			if state >= 1000:
				i.modulate = Color(0, 0, 0, 1)
			else:
				i.modulate = Color(1, 1, 1, 1)
	$MoveObjects/worldcompleted.text = tr("GAME_WorldClear").format({"world" : tr("GAME_World" + str(world))})
	$MoveObjects/Regular/NextExit.text = tr("GAME_WorldNext").format({"world" : str(world + 1)})
	$MoveObjects/Regular/WorldName.text = tr("GAME_World" + str(world + 1))
	$MoveObjects/Regular/WorldDesc.text = tr("GAME_World" + str(world + 1) + "_D")
	clear_song = $Music.get_node("Clear" + str(world)) as AudioStreamPlayer
	clear_song.play()
	if world == 4:
		$MoveObjects/Elysian.visible = true
	$MoveObjects/Canny/CannySprite.texture = Master.costume.graphic
	$MoveObjects/Canny/CannySprite.material = Master.costume.material
	$MoveObjects/Path2D/PathFollow2D/CannyGrindRail/CannySprite.texture = Master.costume.graphic
	$MoveObjects/Path2D/PathFollow2D/CannyGrindRail/CannySprite.material = Master.costume.material

func _physics_process(delta: float) -> void:
	if screen != 0:
		$MoveObjects.position.y = lerp($MoveObjects.position.y, -512.0, 0.05)
		if world == 4:
			back_gradient.modulate = lerp(back_gradient.modulate,Color(0, 0, 0, 0),0.02)
			front_gradient.modulate = lerp(front_gradient.modulate,Color(0, 0, 0, 0),0.02)
		else:
			back_gradient.modulate = lerp(back_gradient.modulate,Color.BLACK,0.1)
			front_gradient.modulate = lerp(front_gradient.modulate,Color(0,0,0.2,0.5),0.1)
		$MoveObjects/BG.color = lerp($MoveObjects/BG.color,Color.BLACK,0.1)
	else:
		if Input.is_action_pressed(&"RightClick"):
			$AnimationPlayer.speed_scale = 4.0
			clear_song.pitch_scale = 4.0
			$Skipping__.visible = true
			$SkipAlert.hide()
		else:
			$AnimationPlayer.speed_scale = 1.0
			clear_song.pitch_scale = 1.0
			$Skipping__.visible = false
		
		if Input.is_action_just_pressed(&"Pause"):
			clear_song.stop()
			$AnimationPlayer.speed_scale = 0.0
			_on_animation_player_animation_finished(&"Placeholder")
		
		if anim_buffer < ANIM_BUFFER_TIME:
			anim_buffer += 1
		else:
			$AnimationPlayer.play(cutscene)
	
	if world_modulating == MODULATES.DARK:
		if world_sprite.modulate.v < 1.0:
			world_sprite.modulate.v += 0.02
		else:
			world_sprite.modulate.v = 1.0
			world_modulating = MODULATES.NONE
	elif world_modulating == MODULATES.FLASH:
		if world_sprite.modulate.v > 1.0:
			world_sprite.modulate.v -= 0.03
		else:
			world_sprite.modulate.v = 1.0
			world_modulating = MODULATES.NONE

func _on_ls_button_pressed() -> void:
	switch.emit(Master.GameScenes.PTHRU_MENU)

func _on_nw_button_pressed() -> void:
	back.emit(world + 1)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	screen = 1
	$Music.get_node("From" + str(world)).play()
	
	$AnimationPlayer.speed_scale = 1.0
	clear_song.pitch_scale = 1.0
	$Skipping__.visible = false

func do_confetti():
	pass

func world_unlock():
	if world_sprite.modulate == Color(0, 0, 0, 1):
		world_modulating = MODULATES.DARK
		$Sounds/unlock.play()
	elif world_sprite.modulate == Color(1, 1, 1, 1):
		world_sprite.modulate = Color(1.5, 1.5, 1.5, 1)
		world_modulating = MODULATES.FLASH
