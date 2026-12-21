class_name Utils


const COSTUMES_DIR := "res://assetsNEW/scenes/utils/costumes/"

static var costumes : Dictionary[StringName, Costume] = {}

static var unlocked_costumes : Dictionary[StringName, bool] = {}

static var version_text := "v1.0.3b"


static func _static_init() -> void:
	for file in ResourceLoader.list_directory(COSTUMES_DIR):
		var id := StringName(file.get_basename())
		costumes[id] = load(COSTUMES_DIR.path_join(file)) as Costume
		unlocked_costumes[id] = false


static func update_unlocked_skins() -> void:
	for key in Master.save_data.unlocks:
		if key.begins_with("costume_"):
			unlocked_costumes[StringName(key.trim_prefix("costume_"))] = Master.save_data.unlocks[key]


static func update_copycat() -> void:
	var copycat := costumes[&"copycat"]
	var slot := Master.save_data.art_slot
	var base_costume_id: StringName = Master.save_data.get(Paint.COSTUME_SAVE_PROPERTIES[slot])
	var base_costume := costumes[base_costume_id]
	copycat.ghost_costume = base_costume.ghost_costume
	var image := base_costume.graphic.get_image()
	image.convert(Image.FORMAT_RGBA8)
	copycat.graphic = ImageTexture.create_from_image(image)
	var art_path := Paint.ART_DIR.path_join(Paint.ART_FILE_FORMAT % slot)
	if not FileAccess.file_exists(art_path):
		return
	var art := Image.load_from_file(art_path)
	if not art:
		return
	art.convert(Image.FORMAT_RGBA8)
	art.resize(512, 512, Image.INTERPOLATE_NEAREST)
	var offset := (image.get_size() - Vector2i(512, 512)).maxi(0) / 2
	image.blend_rect(art, Rect2i(Vector2i.ZERO, Vector2i(512, 512)), offset)
	if not copycat.graphic:
		copycat.graphic = ImageTexture.create_from_image(image)
	else:
		copycat.graphic.update(image)
	if Master.save_data.current_costume == &"copycat":
		Master.current.update_costume()


static func format_seconds(time : float) -> String:
	if is_finite(time):
		var minutes := time / 60
		var seconds := fmod(time, 60)
		return "%02d:%02d" % [minutes, seconds]
	else:
		return "--:--"


static func format_seconds_speedrun(time : float) -> String:
	if is_finite(time):
		var minutes := fmod(time / 60, 60)
		var hours := time / 3600
		var seconds := fmod(time, 60)
		var msec := fmod(time, 1) * 100
		return "%02d:%02d:%02d.%02d" % [hours, minutes, seconds, msec]
	else:
		return "--:--:--.--"


static func format_seconds_mil(time : float) -> String:
	if is_finite(time):
		var msec := fmod(time, 1) * 100
		return ".%02d" % [msec]
	else:
		return ".--"


static func filter_strings(strings: PackedStringArray, method: Callable) -> PackedStringArray:
	var filtered := PackedStringArray()
	for s in strings:
		if method.call(s):
			filtered.append(s)
	return filtered

#lerp with t^4
#func smoothMove(obj, start, end, duration : float):
	#var t : float
	#var start_time = Time.get_ticks_msec()
	#while t <= 1.0:
		#var current_time = Time.get_ticks_msec()
		#t = (current_time - start_time) / (duration * 1000)
		#if t > 1.0:
			#obj = end
			#return
		#obj = (end * t) + (start * (1 - t))
