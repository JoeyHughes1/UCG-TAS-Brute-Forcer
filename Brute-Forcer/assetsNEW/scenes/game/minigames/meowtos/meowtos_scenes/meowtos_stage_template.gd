extends MinigameScene
class_name MeowtosStage

@export var HUD : MeowtosHUD

@export var grid : TileMapLayer
@export var floor : Node2D
@export var player : MeowtosPlayer
@export var enemy_folder : Node2D

@export var song_start : AudioStreamPlayer
@export var song_main : AudioStreamPlayer
@export var song_end : AudioStreamPlayer

signal motos_progress
signal _no_enemies_left

var enemies_left: int:
	set(value):
		enemies_left = value
		if enemies_left <= 0:
			_no_enemies_left.emit()
var meteor_active := false
@export var meteor_countdown := 1200

var score := 0

func _ready():
	song_start.finished.connect(game_start)
	song_end.finished.connect(game_finish)
	_no_enemies_left.connect(game_end)
	HUD.start_button.pressed.connect(game_intro)
	HUD.lives_text.text = "Lives:" + str(parent.lives)
	HUD.total_text.text = "Score:" + str(parent.score)
	
	grid.modulate.a = 0.0
	for i in grid.get_used_cells():
		var floor_tile = load("uid://m1eikf4kq8bb").instantiate()
		floor_tile.global_position = Vector2(i.x * 32 + 16, i.y * 32 + 16)
		floor.add_child(floor_tile)
	
	player.died.connect(player_died)
	for i in enemy_folder.get_children():
		i.target = player
		i.died.connect(enemy_died)
		enemies_left += 1
	

func _physics_process(delta):
	if meteor_active and meteor_countdown < 0:
		spawn_meteor()
		meteor_countdown = 120
	elif meteor_active:
		meteor_countdown -= 1

func game_finish():
	parent.score += score
	switch.emit(Meowtos.GameScenes.LEVEL1)

func enemy_died(value):
	score += value
	enemies_left -= 1
	HUD.score_text.text = "Earnings:" + str(score)

func player_died(value):
	if song_end.playing:
		pass
	elif parent.lives > 0:
		parent.lives -= 1
		switch.emit(Meowtos.GameScenes.LEVEL1)
	else:
		switch.emit(Meowtos.GameScenes.DEATH)

func spawn_meteor():
	#var scene_collection = $Grid.tile_set.get_source(0)
	#if scene_collection is TileSetScenesCollectionSource:
		#for i in scene_collection.get_scene_tiles_count():
			#var id = scene_collection.get_scene_tile_id(i)
			#var scene = scene_collection.get_scene_tile_scene(id)
			#scene.pitfall()
	var all_floors = floor.get_children()
	var chosen_floor = all_floors[randi()% all_floors.size()]
	chosen_floor.pitfall()

func game_intro():
	HUD.start_screen.visible = false
	song_start.play()

func game_start():
	player.playmode = true
	for i in enemy_folder.get_children():
		i.playmode = true
	meteor_active = true
	song_main.play()

func game_end():
	song_main.stop()
	song_end.play()

func _on_sfx_start_finished() -> void:
	game_start()
