extends Node2D
class_name ThoughtDisplayer

## size of individual frames
const FRAME_SIZE := Vector2(109, 89)
## file extension of thought info CSV sheets
const INFO_EXT: String = ".csv"

## emitted when an animation finishes playing
signal animation_finished()

class TVAnimation:
	var path: String
	var fps: float
	var total_frames: int = -1
	var loops: int

## directory of texture files
@export_dir var textures_path: String
## list of csv files to load animations from. the name of each file (minus
## the extension) is used as the category name for those animations.
@export_file("*" + INFO_EXT) var thought_categories: Array[String]
## Thought sprite node
@export var thought_sprite: Sprite2D
## TV static animation node
@export var tv_static: CanvasItem
## Minimum amount of time to show the TV static before playing animation
@export var tv_static_time: float
## Autoplay a given thought category whenever any animation finishes
@export var autoplay_fallback: bool = false
## Thought category to autoplay after any animation
@export var fallback_category: String = ""

var categories: Dictionary = {}
var current_category: String = ""
var current_animation: TVAnimation = null
var current_frame: float = 0.0
var loops: int = 0
# whether an animation is currently loading
var loading: bool = false
# amount of time the animation has been loading
var load_time: float = 0.0
var tween: Tween = null

func _ready() -> void:
	for path in thought_categories:
		load_animation_info(path)

func _process(delta: float) -> void:
	if loading:
		load_time += delta
		if load_time >= tv_static_time:
			var status = ResourceLoader.load_threaded_get_status(current_animation.path)
			if status == ResourceLoader.THREAD_LOAD_LOADED:
				_start_playback()
	
	if not loading and current_animation:
		current_frame += delta * current_animation.fps
		if current_frame >= current_animation.total_frames:
			current_frame = 0
			loops += 1
			if loops > current_animation.loops:
				tv_static.visible = true
				current_animation = null
				current_category = ""
				animation_finished.emit()
				if autoplay_fallback:
					play_thought(fallback_category)
				return
		thought_sprite.frame = int(current_frame)
	
	if Input.is_action_pressed("TVDebug"):
		$debug.visible = true
	else:
		$debug.visible = false

func play_thought(category: String) -> void:
	if category == current_category:
		return
	current_category = category
	var category_thoughts := categories.get(category) as Array[TVAnimation]
	if category_thoughts:
		current_animation = category_thoughts.pick_random() as TVAnimation
		if current_animation:
			ResourceLoader.load_threaded_request(current_animation.path)
			loading = true
			tv_static.visible = true
			load_time = 0.0
		$debug.text = category + "\n" + current_animation.path.split("/")[-1]
	else:
		push_error("Thought category %s does not exist." % category)


func _start_playback() -> void:
	# retrieve and set up texture
	var texture := ResourceLoader.load_threaded_get(current_animation.path) as Texture2D
	thought_sprite.texture = texture
	thought_sprite.hframes = texture.get_width() / FRAME_SIZE.x
	thought_sprite.vframes = texture.get_height() / FRAME_SIZE.y
	
	thought_sprite.frame = 0
	
	tv_static.visible = false
	loading = false
	current_frame = 0
	loops = 0

func load_animation_info(path: String) -> void:
	var category = path.get_file().trim_suffix(INFO_EXT)
	var file = FileAccess.open(path, FileAccess.READ)
	
	var animations: Array[TVAnimation] = []
	
	var line := file.get_csv_line()
	while not file.eof_reached():
		line = file.get_csv_line()
		if line.size() < 4:
			break
		
		var anim := TVAnimation.new()
		anim.path = textures_path + "/%s/%s.png" % [category, line[0]]
		anim.total_frames = int(line[1])
		anim.fps = float(line[2])
		anim.loops = int(line[3])
		
		animations.append(anim)
	
	categories[category] = animations
	
	file.close()
