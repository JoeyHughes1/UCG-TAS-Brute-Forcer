@tool
extends Node2D
class_name UncannyLevel

enum LevelPhases {
	PREP = 0,
	ACTIVE = 1,
	REST = 2,
	END = 3
}

signal tv_thought
signal pause

@export var music : Master.Music
@export var bounds := 256:
	set(value):
		bounds = value
		queue_redraw()
@export var mirror_level : bool = false

@export var extra_time : float

@export var camera : Camera2D
@export var HUD : UncannyHUD
@export var rounds : Array[Node2D]
@export var golfer_folder : Node2D
@export var player_ghost : PlayerGhost

var phase : LevelPhases = LevelPhases.PREP
var round := 0
var score := 0:
	set(value):
		score = value
		HUD.scoring.text = "[wave] " + str(score) + " !"
var golfers_left := 0:
	set(value):
		golfers_left = value
		HUD.remaining.text = str(golfers_left)
var time_elapsed := 180.0

func _ready():
	score = 0
	camera.limit_left = -bounds - 256
	camera.limit_right = bounds
	camera.limit_top = -bounds
	camera.limit_bottom = bounds
	if mirror_level:
		camera.zoom.x = -camera.zoom.x
	var p_blip : MinimapBlip = MinimapBlip.initialize(HUD.minimap, HUD.map_radius, bounds, player_ghost)
	HUD.minimap.add_child(p_blip)
	HUD.round_anim.play(&"RoundStarting")

func _process(delta):
	if Engine.is_editor_hint():
		return
	if phase == LevelPhases.ACTIVE:
		time_elapsed -= delta
		HUD.timer.text = str(int(floor(time_elapsed)))
		if time_elapsed <= 0:
			phase = LevelPhases.END

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	camera.global_position = player_ghost.global_position - Vector2(128, 0)
	match phase:
		LevelPhases.ACTIVE:
			if golfers_left <= 0:
				round_end()
	
	#TODO: For debug only!
	if Input.is_action_just_pressed(&"Teleport"):
		player_ghost.active = !player_ghost.active

func round_start() -> void:
	for i in rounds[round % rounds.size()].get_children():
		var e : EnemyGolfer = EnemyGolfer.initialize(self, i.global_position)
		golfer_folder.add_child(e)
		var e_blip : MinimapBlip = MinimapBlip.initialize(HUD.minimap, HUD.map_radius, bounds, e)
		HUD.map_golfers.add_child(e_blip)
		golfers_left += 1
	phase = LevelPhases.ACTIVE

func round_end():
	for i in HUD.map_golfers.get_children():
		i.queue_free()
	phase = LevelPhases.REST
	time_elapsed += extra_time
	round += 1
	HUD.round_text.text = "ROUND " + str(round + 1)
	HUD.round_anim.play(&"RoundStarting")

func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(-bounds, -bounds, bounds * 2, bounds * 2), Color.TOMATO, false, 4.0)
