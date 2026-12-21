extends Menu

const VID_DIR = "user://videos"

var videos : Array[VideoStreamTheora]

var autoplay := false

func _ready():
	play_music.emit(music)
	var directory = DirAccess.open(VID_DIR)
	if directory == null:
		DirAccess.make_dir_absolute(VID_DIR)
		directory = DirAccess.open(VID_DIR)
	if directory.get_files().size() != 0:
		for file in directory.get_files():
			if file.ends_with(".ogv"):
				var video = VideoStreamTheora.new()
				video.set_file(VID_DIR + "/" + file)
				videos.append(video)
		$Vid.set_stream(videos[randi_range(0, videos.size() - 1)])
		$Vid.play()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Skip"):
		autoplay = !autoplay
	if Input.is_action_just_pressed("Restart"): 
		$Vid.set_stream(videos[randi_range(0, videos.size() - 1)])
		$Vid.play()

func _on_vid_finished() -> void:
	if autoplay:
		$Vid.set_stream(videos[randi_range(0, videos.size() - 1)])
		$Vid.play()
	else:
		switch.emit(Master.GameScenes.EXTRAS_MENU)

		#$Vid.stream = load("res://%s/%s" % [VID_DIR, videos[randi_range(0, videos.size() - 1)]])
