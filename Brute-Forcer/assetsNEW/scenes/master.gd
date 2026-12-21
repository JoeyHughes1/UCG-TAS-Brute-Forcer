extends Node2D
class_name Master

static var game_data : GameData = GameData.new()
static var save_data : SaveData = SaveData.new()

static var current : Master = null

static var costume : Costume:
	get(): return Utils.costumes[save_data.current_costume]
static var ghost_costume : Costume:
	get(): return Utils.costumes[costume.ghost_costume]

## The list of all packed scenes that can be switched to/overlayed.
## MUST match the enum order on the botton as well.
@export_file("*.tscn") var game_scene_paths : Array[String] = []
var packed_game_scenes : Array[PackedScene] = []

enum GameScenes {
	GAME_LOAD,#0
	TITLE,#1
	MAIN_MENU,#2
	GAME_MENU,#3
	PTHRU_SELECT,#4
	PTHRU_MENU,#5
	PTHRU_MANAGER,#6
	PAUSE_MENU,#7
	WORLD_RESULTS,#8
	SETTINGS_MENU,#9
	ACHIEVEMENTS_MENU,#10
	EXTRAS_MENU,#11
	CREDITS,#12
	COSTUME_HOUSE,#13
	EXIT_GAME,#14
	CONFIRM,#15
	PTHRU_MAKE,#16
	WORLD_SELECT,#17
	MINIGAME_MENU,#18
	MINIGAME_ARTIST,#19
	MINIGAME_PHONE,#20
	MINIGAME_BINGBALL,#21
	MINIGAME_BART,#22
	MINIGAME_MEOWL,#23
	ENDING,#24
	ATTRACT_DEMO,#25
	EDITOR_MENU,#26
	EDITOR_PLAY,#27
	EDITOR_EDIT,#28
	ENDLESS_TITLE,#29
	ENDLESS,#30
	ENDLESS_LOSE,#31
	MINIGAME_TYPING,#32
	FINAL_RESULTS,#33
	MODS_MENU,#34
	PAUSE_MINIGAME,#35
	START_CRACKTRO,#36
	EDITOR_PTHRU,#37
	EDITOR_RESULTS,#38
	PLAYTEST_VIEWER,#39
	UNCANNY_MENU,#40
	UNCANNY,#41
	SOUND_TEST,#42
	UNCANNY_DASH,#43
	MEOWL_VIDEO,#44
	HOUSE_LIST#45
}

@export var songs : Array[AudioStreamPlayer]
var current_song : AudioStreamPlayer
var current_song_ID : int = -2
enum Music {
	NONE = -2,
	IGNORE = -1,
	TITLE = 0,
	MENU = 1,
	W0 = 2,
	W1 = 3,
	W2 = 4,
	W3 = 5,
	W4 = 6,
	WP = 7,
	WALL = 8,
	PEACE = 9,
	BOSS = 10,
	ENDLESS = 11,
	ENDLESS_DEMON = 12,
	RADICAL_DEMON = 13,
	CUSTOM = 14,
	EDITOR_RESULTS = 15,
	ENDLESS_TITLE = 16,
	SECRET_MARCY = 17
}

@export_dir var mod_icons_dir: String

@export var prism_count_unlocks : Dictionary[StringName, int] = {}

## The bottom scene of the stack.
## Cannot quit from this scene.
var base_scene : GameScene
## The stack of overlays on top of the base scene.
var overlays : Array[GameScene] = []

@export var _menu_select: AudioStreamPlayer
@export var _menu_back: AudioStreamPlayer

@onready var thinker = $HUD/Thinker as Sprite2D
@onready var menu_bg = $BG as CanvasLayer

@onready var secret_key_anim = $SecretKeyAnim/Anim as AnimationPlayer

var customPath := ""
var customIdx := 0
var customLevelNames := []
var oldCustomSong := ""
var customSong := ""
var customSongBpm := 120
var customSongLoopPoint := 0.0
var customWorldName := ""

static var isWoke = false # enables pronouns

@onready var unlock_presents: Node2D = $HUDMods/UnlockPresents
var unopened_presents: Dictionary[UnlockPresent, StringName] = {}
signal _present_clicked()

func _enter_tree() -> void:
	current = self
	packed_game_scenes.resize(game_scene_paths.size())
	packed_game_scenes[GameScenes.START_CRACKTRO] = load(game_scene_paths[GameScenes.START_CRACKTRO])
	packed_game_scenes[GameScenes.GAME_LOAD] = load(game_scene_paths[GameScenes.GAME_LOAD])

func _exit_tree() -> void:
	if current == self:
		current = null

func _ready() -> void:
	get_tree().auto_accept_quit = false
	RenderingServer.set_default_clear_color(Color(0, 0, 0, 1))
	#await save_data.load_save()
	switch_scene(GameScenes.GAME_LOAD)
	var p : PthruData = PthruData.new()
	p.pthru_name = "testmode"
	p.player_name = "fucker"
	p.furthest_world_ID = 7
	p.furthest_level_ID = 999999
	p.total_prisms = 9999 # Brute-forcer added, so can get through prism walls
	p.modifiers = Modifiers.new()
	game_data.current_pthru = p

func update_costume() -> void:
	thinker.texture = costume.graphic
	thinker.material = costume.material

func load_scenes() -> void:
	var load_task := WorkerThreadPool.add_group_task(
		(func(i: int):
			var path := game_scene_paths[i]
			if not path.is_empty() and packed_game_scenes[i] == null:
				var start := Time.get_ticks_usec()
				packed_game_scenes[i] = load(path)
			),
		game_scene_paths.size(), -1, true
	)
	WorkerThreadPool.wait_for_group_task_completion(load_task)
	#for i in game_scene_paths.size():
		#var path := game_scene_paths[i]
		#if not path.is_empty():
			#packed_game_scenes[i] = load(path)
			#ResourceLoader.load_threaded_request(game_scene_paths[i], "", true)
		#await get_tree().create_timer(5.0 / float(game_scene_paths.size())).timeout

## Switches from the current base scene to a new bWase scene.
## Quits all current overlays.
func switch_scene(to_scene : GameScenes, with_state : int = 0) -> void:
	leave_scene()
	
	base_scene = _get_scene(to_scene).instantiate() as GameScene
	base_scene.switch.connect(switch_scene)
	base_scene.overlay.connect(overlay_scene)
	base_scene.state = with_state
	base_scene.play_music.connect(play_music)
	add_child.call_deferred(base_scene)

## Brute-forcer added: Leaves the scene, so there is no scene
func leave_scene() -> void:
	if is_instance_valid(base_scene):
		base_scene.queue_free()
	for overlay in overlays:
		overlay.queue_free()
	overlays.clear()
	
	thinker.visible = true
	menu_bg.visible = true

## Overlays a new scene on top of this scene.
func overlay_scene(to_scene : GameScenes, with_state : int = 0) -> void:
	var overlay := _get_scene(to_scene).instantiate() as GameScene
	if overlay.pause_last_scene:
		get_topmost_scene().process_mode = Node.PROCESS_MODE_DISABLED
	if overlay.hide_last_scene:
		get_topmost_scene().visible = false
	
	overlay.switch.connect(switch_scene)
	overlay.overlay.connect(overlay_scene)
	overlay.back.connect(back)
	overlay.state = with_state
	overlays.append(overlay)
	add_child.call_deferred(overlay)

func _get_scene(scene: GameScenes) -> PackedScene:
	#if packed_game_scenes[scene] == null:
		#var path := game_scene_paths[scene]
		#if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
			#packed_game_scenes[scene] = ResourceLoader.load_threaded_get(path)
		#else:
			#packed_game_scenes[scene] = load(path)
	return packed_game_scenes[scene]

## Quits the current overlay, returns to the old scene.
## Only call back when we have an overlay.
func back(with_state : int = 0) -> void:
	assert(overlays.size() > 0, "Called back with no overlays.")
	overlays[-1].queue_free()
	overlays.remove_at(overlays.size() - 1)
	
	get_topmost_scene().set_deferred("process_mode", Node.PROCESS_MODE_INHERIT)
	get_topmost_scene().visible = true
	get_topmost_scene().on_overlay_return(with_state)

func get_topmost_scene() -> GameScene:
	return base_scene if overlays.is_empty() else overlays[-1]

func play_music(new_song_ID : Music, pitch : float = 1.0, pause : bool = false) -> void:
	pass
	# Change Music
	#current_song_ID = new_song_ID
	#if new_song_ID == Master.Music.CUSTOM:
		#if current_song != null and (current_song != songs[new_song_ID] or new_song_ID == Master.Music.NONE):
			#current_song.stop()
			#current_song.pitch_scale = 1.0
			#current_song = null
		#if oldCustomSong != customSong:	
			#for song_ID in songs.size():
				#var song := songs[song_ID]
				#if song_ID == new_song_ID:
					#if song != current_song:
						#current_song = song
						#current_song.playing = true
			#oldCustomSong = customSong
			#$Music/CustomSong.stream = AudioStreamOggVorbis.load_from_file(customPath.path_join(customSong))
			#if $Music/CustomSong.stream == null:
				#$Music/CustomSong.stream = load("res://assetsNEW/music/musOops.ogg")
			#$Music/CustomSong.stream.bpm = customSongBpm
			#$Music/CustomSong.stream.loop_offset = customSongLoopPoint
			#current_song.play()
	#if new_song_ID != Master.Music.IGNORE:
		#if current_song != null and (current_song != songs[new_song_ID] or new_song_ID == Master.Music.NONE):
			#current_song.stop()
			#current_song.pitch_scale = 1.0
			#current_song = null
		#if new_song_ID != Master.Music.NONE:
			#for song_ID in songs.size():
				#var song := songs[song_ID]
				#if song_ID == new_song_ID:
					#if song != current_song:
						#current_song = song
						#current_song.playing = true
					#current_song.pitch_scale = pitch
	#else:
		#if current_song != null:
			#current_song.pitch_scale = pitch
			#current_song.set_stream_paused(pause)



static func play_select_sound() -> void:
	if current:
		current._menu_select.play()

static func play_back_sound() -> void:
	if current:
		current._menu_back.play()

static func play_key_anim() -> void:
	if current:
		current.secret_key_anim.play(&"Anim")

func format_seconds(time : float) -> String:
	if is_finite(time):
		var minutes := time / 60
		var seconds := fmod(time, 60)
		return "%02d:%02d" % [minutes, seconds]
	else:
		return "--:--"

func update_mods(mod_data: Modifiers) -> void:
	for child in $HUDMods/ModIcons.get_children():
		child.queue_free()
	for mod in mod_data.mods:
		if mod_data.mods[mod]:
			var icon = TextureRect.new()
			icon.texture = load(mod_icons_dir.path_join(mod + ".png")) as Texture2D
			if not icon.texture:
				icon.free()
				continue
			icon.pivot_offset = icon.texture.get_size() * 0.5
			var tween = icon.create_tween()
			tween.set_trans(Tween.TRANS_CUBIC)
			tween.tween_property(icon, ^"scale", Vector2(1.5, 1.5), 0.25)
			tween.tween_property(icon, ^"scale", Vector2.ONE, 0.25)
			$HUDMods/ModIcons.add_child(icon)

func award_unlock(unlock: StringName) -> void:
	if not save_data:
		return
	if not save_data.unlocks.has(unlock):
		return
	if save_data.unlocks[unlock]:
		return
	if save_data.pending_unlocks.has(unlock):
		return
	for prefix in SaveData.HIDDEN_UNLOCK_PREFIXES:
		if unlock.begins_with(prefix):
			save_data.unlocks[unlock] = true
			save_data.write_save()
			return
	save_data.pending_unlocks.append(unlock)
	save_data.write_save()
	add_present(unlock, true)
	var all_unlocked := true
	for u in save_data.unlocks:
		if u == &"mod_god":
			continue
		if not save_data.unlocks[u]:
			var pending := false
			for p: StringName in unopened_presents.values():
				if p == u:
					pending = true
					break
			if pending:
				continue
			all_unlocked = false
			break
	if all_unlocked:
		award_unlock(&"mod_god")

func restore_presents() -> void:
	for unlock in save_data.pending_unlocks:
		add_present(unlock, false)

func add_present(unlock: StringName, play_sound: bool) -> void:
	for child in unlock_presents.get_children():
		var present = child.get_child(0) as UnlockPresent
		if unopened_presents.has(present):
			continue
		unopened_presents[present] = unlock
		present.show()
		if play_sound:
			$HUDMods/sfxPresentGet.play()
		present.scale = Vector2(0.25, 0.25)
		create_tween().tween_property(present, ^"scale", Vector2(0.2, 0.2), 0.5).set_trans(Tween.TRANS_CUBIC)
		return

func open_presents() -> void:
	if unopened_presents.is_empty():
		return
	$HUDMods/InputEater.show()
	$HUDMods/InputEater.grab_focus.call_deferred()
	$HUDMods/InputEater.grab_click_focus.call_deferred()
	$HUDMods/Darkener.show()
	$HUDMods/Darkener.modulate.a = 0.0
	create_tween().tween_property($HUDMods/Darkener, ^"modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_CUBIC)
	var presents = unopened_presents.keys() as Array[UnlockPresent]
	presents.reverse()
	for p in presents:
		var unlock = unopened_presents[p]
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(p, ^"global_position", Vector2(512.0, 256.0), 1.0)
		tween.parallel().tween_property(p, ^"scale", Vector2.ONE, 1.0)
		$HUDMods/sfxPresentFly.play()
		await tween.finished
		p.open(unlock)
		await p.present_opened
		save_data.unlocks[unlock] = true
		save_data.pending_unlocks.erase(unlock)
		save_data.write_save()
		await _present_clicked
		p.reset()
		p.hide()
		p.position = Vector2.ZERO
	unopened_presents.clear()
	create_tween().tween_property($HUDMods/Darkener, ^"modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC)
	$HUDMods/InputEater.hide()

func _notification(notif: int) -> void:
	if notif == NOTIFICATION_WM_CLOSE_REQUEST:
		save_data.write_save()
		ModLoader.quit_cleanly()
		get_tree().quit()


func _on_input_eater_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"Click"):
		_present_clicked.emit()
