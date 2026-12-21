class_name Paint
extends Menu


const ART_DIR := "user://cat_artist"
const ART_FILE_FORMAT := "art%d.png"
const ART_PATH := "user://catartist.png"
const PALETTE_BUTTON_SIZE := Vector2(32.0, 32.0)
const CANVAS_RECT := Rect2i(Vector2i.ZERO, Vector2i(512, 512))
const CANVAS_SCALE := Vector2(4.0, 4.0)
const CANVAS_SIZE := Vector2(CANVAS_RECT.size) / CANVAS_SCALE
const COSTUME_SAVE_PROPERTIES : Array[StringName] = [
	&"art1_costume",
	&"art2_costume",
	&"art3_costume",
]
const DANCE_COOLDOWN := 15.0


@export var palette : PackedColorArray
@export var dialogues : Dictionary[StringName, ArtistDialogue] = {}

@export_group("Internal References")
@export var _slot_buttons : Array[Button]
@export var _slot_costume_previews : Array[TextureRect]
@export var _slot_art_previews : Array[TextureRect]
@export var _dialogue_bubble : CanvasItem
@export var _dialogue_label : Label
@export var _dialogue_advance : TextureButton


var _current_color := 0
var _brush_extents := 0
var _primary_erase := false
var _fill_mode := false
var _palette_button_group := ButtonGroup.new()
var _last_mouse_pos := Vector2.ZERO
var _canvas_image : Image
var _canvas_texture : ImageTexture
var _slot_costumes : Array[int]
var _slot_images : Array[Image]
var _slot_textures : Array[ImageTexture]
var _unlocked_costumes : Array[StringName] = []
var _costume := 0
var _slot := 0:
	set(value):
		_slot = clampi(value, 0, 2)

var _intro_tween : Tween = null
var _ask_tween : Tween = null
var _ask_talk_tween : Tween = null
var talking: bool = false
var _dance_cooldown := DANCE_COOLDOWN
var _allow_dancing := true
var goodbye: bool = false

@onready var assistant : AnimatedSprite2D = $SidebarLayer/Assistant
var assistant_target_pos := Vector2(208.0, 80.0)
@onready var assistant_ask: Control = $SidebarLayer/AssistantAsk

func _ready() -> void:
	%sfxDingDong.play()
	Utils.update_unlocked_skins()
	for costume_id in Utils.unlocked_costumes:
		if costume_id != &"copycat" and Utils.unlocked_costumes[costume_id]:
			_unlocked_costumes.append(costume_id)
	
	if not DirAccess.dir_exists_absolute(ART_DIR):
		DirAccess.make_dir_absolute(ART_DIR)
	
	_slot_costumes.resize(3)
	_slot_images.resize(3)
	_slot_textures.resize(3)
	for i in 3:
		_load_slot(i)
	_slot_buttons[Master.save_data.art_slot].button_pressed = true
	_select_slot.call_deferred(Master.save_data.art_slot)
	
	if FileAccess.file_exists(ART_PATH):
		_canvas_image = Image.load_from_file(ART_PATH)
	else:
		_canvas_image = Image.create_empty(CANVAS_SIZE.x, CANVAS_SIZE.y, false, Image.FORMAT_RGBA8)
	_canvas_texture = ImageTexture.create_from_image(_canvas_image)
	%Canvas.texture = _canvas_texture
	for i in palette.size():
		var button := _make_palette_button(i)
		%PaletteButtons.add_child(button)
		if i == 0:
			button.button_pressed = true
	
	_intro_tween = create_tween()
	_intro_tween.tween_property(assistant, ^"global_position", assistant_target_pos, 1.0)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_callback(_show_ask_dialogue.bind(&"MINIGAME_ArtAssistGreet"))
	_intro_tween.tween_callback(_dialogue_bubble.hide).set_delay(5.0)
	_intro_tween.tween_callback(assistant.play.bind(&"idle"))
	#intro_tween.tween_callback($SidebarLayer/IntroBubble.show)
	#intro_tween.tween_callback($SidebarLayer/IntroBubble.hide).set_delay(5.0)


func _physics_process(delta: float) -> void:
	if _allow_dancing:
		_dance_cooldown -= delta
		if _dance_cooldown <= 0.0:
			assistant.play(&"dance")
	else:
		_dance_cooldown = DANCE_COOLDOWN


func _exit_tree() -> void:
	if not Master.current:
		return
	await Master.save_data.write_save()
	Utils.update_copycat()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"Pause"):
		if _allow_dancing:
			_on_assistant_pressed()
		elif %AssistantAsk.visible and not _ask_tween.is_running():
			_close_ask()
	elif event is InputEventMouseButton:
		if _dance_cooldown <= 0.0:
			assistant.play(&"idle")
		_dance_cooldown = DANCE_COOLDOWN
	elif event is InputEventMouse:
		var mouse_pos: Vector2 = (event.global_position - Vector2(256.0, 0.0)) / CANVAS_SCALE
		if not CANVAS_RECT.has_point(Vector2i(mouse_pos)):
			_last_mouse_pos = mouse_pos


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var mouse_pos: Vector2 = (event.global_position - Vector2(256.0, 0.0)) / CANVAS_SCALE
		if Input.is_action_pressed(&"Click"):
			var color := Color.TRANSPARENT if _primary_erase else palette[_current_color]
			if _fill_mode:
				_flood_fill(Vector2i(mouse_pos), color)
			else:
				for point in Geometry2D.bresenham_line(Vector2i(_last_mouse_pos), Vector2i(mouse_pos)):
					_paint(point, color)
			_slot_textures[_slot].update(_slot_images[_slot])
		elif Input.is_action_pressed(&"RightClick"):
			var color := palette[_current_color] if _primary_erase else Color.TRANSPARENT
			if _fill_mode:
				_flood_fill(Vector2i(mouse_pos), color)
			else:
				for point in Geometry2D.bresenham_line(Vector2i(_last_mouse_pos), Vector2i(mouse_pos)):
					_paint(point, color)
			_slot_textures[_slot].update(_slot_images[_slot])
		_last_mouse_pos = mouse_pos


func _make_palette_button(color_index: int) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = PALETTE_BUTTON_SIZE
	button.toggle_mode = true
	button.button_group = _palette_button_group
	
	var normal_stylebox := StyleBoxFlat.new()
	normal_stylebox.bg_color = palette[color_index]
	button.add_theme_stylebox_override(&"normal", normal_stylebox)
	button.add_theme_stylebox_override(&"hover", normal_stylebox)
	
	var pressed_stylebox := StyleBoxFlat.new()
	pressed_stylebox.bg_color = palette[color_index]
	pressed_stylebox.anti_aliasing = false
	pressed_stylebox.border_color = Color.BLACK if palette[color_index] == Color.WHITE else Color.WHITE
	pressed_stylebox.border_width_left = 3
	pressed_stylebox.border_width_right = 3
	pressed_stylebox.border_width_top = 3
	pressed_stylebox.border_width_bottom = 3
	button.add_theme_stylebox_override(&"pressed", pressed_stylebox)
	
	button.pressed.connect(func(): _current_color = color_index)
	
	return button


func _set_costume(slot: int, costume_index: int) -> void:
	_slot_costumes[slot] = costume_index
	var costume_id := _unlocked_costumes[costume_index]
	var costume := Utils.costumes[costume_id]
	%Costume.texture = costume.graphic
	%Costume.material = costume.material
	var size := Vector2i(costume.graphic.get_size())
	if size.x > 512 or size.y > 512:
		var size_delta := size - Vector2i(512, 512)
		var image := costume.graphic.get_image()
		var cropped := image.get_region(Rect2i(size_delta / 2, Vector2i(512, 512)))
		%Costume.texture = ImageTexture.create_from_image(cropped)


func _load_slot(slot: int) -> void:
	_set_costume(slot, _unlocked_costumes.find(Master.save_data.get(COSTUME_SAVE_PROPERTIES[slot])))
	_slot_costume_previews[slot].texture = %Costume.texture
	_slot_costume_previews[slot].material = %Costume.material
	var art_path := ART_DIR.path_join(ART_FILE_FORMAT % slot)
	if FileAccess.file_exists(art_path):
		_slot_images[slot] = Image.load_from_file(art_path)
		if _slot_images[slot]:
			_slot_images[slot].resize(CANVAS_SIZE.x, CANVAS_SIZE.y, Image.INTERPOLATE_NEAREST)
			_slot_images[slot].convert(Image.FORMAT_RGBA8)
	if not _slot_images[slot]:
		_slot_images[slot] = Image.create(CANVAS_SIZE.x, CANVAS_SIZE.y, false, Image.FORMAT_RGBA8)
	_slot_textures[slot] = ImageTexture.create_from_image(_slot_images[slot])
	_slot_art_previews[slot].texture = ImageTexture.create_from_image(_slot_images[slot])


func _save_slot(slot: int) -> void:
	Master.save_data.set(COSTUME_SAVE_PROPERTIES[slot], _unlocked_costumes[_slot_costumes[slot]])
	_slot_costume_previews[slot].texture = %Costume.texture
	_slot_art_previews[slot].texture.update(_slot_images[slot])
	_slot_images[slot].save_png(ART_DIR.path_join(ART_FILE_FORMAT % slot))


func _select_slot(slot: int) -> void:
	_slot = slot
	%Costume.texture = _slot_costume_previews[slot].texture
	%Costume.material = _slot_costume_previews[slot].material
	%Canvas.texture = _slot_textures[slot]


func _paint(point: Vector2i, color: Color) -> void:
	var image := _slot_images[_slot]
	for y in range(point.y - _brush_extents, point.y + _brush_extents + 1):
		for x in range(point.x - _brush_extents, point.x + _brush_extents + 1):
			if CANVAS_RECT.has_point(Vector2i(x, y)):
				image.set_pixel(x, y, color)


func _flood_fill(point: Vector2i, color: Color) -> void:
	var image := _slot_images[_slot]
	var bounds := Rect2i(Vector2.ZERO, image.get_size())
	
	if not bounds.has_point(point):
		return
	var original := image.get_pixelv(point)
	# nothing needs to happen if the point is already the desired color
	if original.is_equal_approx(color):
		return
	
	# we'll use Rect2is for our "span" structs because they'll use less memory
	# position.x: left edge of span
	# position.y: right edge of span
	# size.x: row of span
	# size.y: direction for span to continue in
	var stack: Array[Rect2i] = [
		Rect2i(point.x, point.x, point.y, 1),
		Rect2i(point.x, point.x, point.y + 1, -1)
	]
	while not stack.is_empty():
		var span: Rect2i = stack.pop_back()
		var left := span.position.x
		var right := span.position.y
		var y := span.size.x
		var dir := span.size.y
		
		var x = left
		if _ff_inside(x, y, bounds, image, original):
			while _ff_inside(x - 1, y, bounds, image, original):
				image.set_pixel(x - 1, y, color)
				x -= 1
			if x < left:
				stack.push_back(Rect2i(x, left, y - dir, -dir))
		while left <= right:
			while _ff_inside(left, y, bounds, image, original):
				image.set_pixel(left, y, color)
				left += 1
			if left > x:
				stack.push_back(Rect2i(x, left - 1, y + dir, dir))
			if left - 1 > right:
				stack.push_back(Rect2i(right + 1, left - 1, y - dir, -dir))
			left += 1
			while left <= right and not _ff_inside(left, y, bounds, image, original):
				left += 1
			x = left

func _ff_inside(x: int, y: int, bounds: Rect2i, image: Image, original: Color) -> bool:
	return bounds.has_point(Vector2i(x, y)) and image.get_pixel(x, y).is_equal_approx(original)

		#var x := left
		#while x >= 0 and image.get_pixel(x, y).is_equal_approx(original):
			#image.set_pixel(x, y, color)
			#x -= 1
		#if x < left:
			#stack.push_back(Rect2i(x, left - 1, y - dir, -dir))
		#


func _show_ask_dialogue(key: StringName) -> void:
	_dialogue_label.text = tr(key)
	_dialogue_label.visible_ratio = 0.0
	_dialogue_bubble.show()
	if _ask_talk_tween:
		_ask_talk_tween.kill()
	talking = true
	%sfxTalking.play()
	_ask_talk_tween = create_tween()
	_ask_talk_tween.tween_property(_dialogue_label, ^"visible_ratio", 1.0, 1.0)
	_ask_talk_tween.tween_callback(func():
		talking = false
	)
	assistant.play(&"wave")


func _show_dialogue(id: StringName) -> void:
	_close_ask()
	_allow_dancing = false
	%AssistantButton.disabled = true
	_dialogue_advance.show()
	
	for line in dialogues[id].lines:
		assistant.play(line.fly_animation)
		await create_tween()\
			.tween_property(assistant, ^"global_position", line.fly_position, line.fly_time)\
			.set_trans(Tween.TRANS_CUBIC)\
			.finished
		assistant.play(line.talk_animation)
		if goodbye == false: %sfxTalking.play()
		talking = true
		assistant.flip_h = line.talk_sprite_flip
		_dialogue_bubble.show()
		_dialogue_label.text = tr(line.text).format({"number": _slot + 1})
		_dialogue_label.visible_ratio = 0.0
		var talk_tween := create_tween()
		talk_tween.tween_property(_dialogue_label, ^"visible_ratio", 1.0, line.talk_time)
		talk_tween.tween_callback(func():
			talking = false
		)
		await _dialogue_advance.pressed
		talk_tween.kill()
		if %sfxTalking.playing:
			%sfxTalking.stop()
			_dialogue_label.visible_ratio = 1.0
			await _dialogue_advance.pressed
		_dialogue_label.visible_ratio = 0.0
		_dialogue_bubble.hide()
	
	assistant.play(&"idle")
	if not assistant.global_position.is_equal_approx(assistant_target_pos):
		await create_tween()\
			.tween_property(assistant, ^"global_position", assistant_target_pos, 1.0)\
			.set_trans(Tween.TRANS_CUBIC).finished
	_dialogue_advance.hide()
	%AssistantButton.disabled = false
	_allow_dancing = true


func _on_prev_costume_pressed() -> void:
	_set_costume(_slot, posmod(_slot_costumes[_slot] - 1, _unlocked_costumes.size()))


func _on_next_costume_pressed() -> void:
	_set_costume(_slot, posmod(_slot_costumes[_slot] + 1, _unlocked_costumes.size()))


func _on_assistant_pressed() -> void:
	_intro_tween.kill()
	_allow_dancing = false
	$SidebarLayer/IntroBubble.hide()
	_show_ask_dialogue(&"MINIGAME_ArtAssistCheck")
	assistant_ask.show()
	if _ask_tween:
		_ask_tween.kill()
	_ask_tween = create_tween()
	_ask_tween.tween_property(assistant_ask, ^"position:x", 0.0, 0.5)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _on_tutorial_pressed() -> void:
	_show_dialogue(&"tutorial")


func _on_art_tips_pressed() -> void:
	_show_dialogue(&"art_tips")


func _on_you_smell_pressed() -> void:
	_show_dialogue(&"mean")


func _on_introductions_pressed() -> void:
	_show_dialogue(&"who")


func _on_costumes_pressed() -> void:
	_show_dialogue(&"costumes")


func _on_save_pressed() -> void:
	_show_dialogue(&"save")
	Master.save_data.art_slot = _slot
	_save_slot(_slot)


func _on_nevermind_pressed() -> void:
	_close_ask()

func _close_ask() -> void:
	if _ask_talk_tween:
		_ask_talk_tween.kill()
	talking = false
	_dialogue_bubble.hide()
	_allow_dancing = true
	assistant.play(&"idle")
	if _ask_tween:
		_ask_tween.kill()
	_ask_tween = create_tween()
	_ask_tween.tween_property(assistant_ask, ^"position:x", -256.0, 0.5)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	_ask_tween.tween_callback(assistant_ask.hide)


func _on_exit_pressed() -> void:
	goodbye = true
	%sfxTalking.stop()
	%sfxByeBye.play()
	await _show_dialogue(&"exit")
	Master.save_data.art_slot = _slot
	switch.emit(Master.GameScenes.COSTUME_HOUSE)


func _on_sfx_talking_finished():
	if talking: %sfxTalking.play()


func _on_draw_mode_toggled(toggled_on: bool) -> void:
	_primary_erase = toggled_on


func _on_fill_mode_toggled(toggled_on: bool) -> void:
	_fill_mode = toggled_on
