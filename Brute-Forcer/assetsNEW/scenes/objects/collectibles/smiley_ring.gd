@tool
extends Collectible
class_name SmileyRing
@export var redoable := false
@export var ring_bell := true
@export var c_parent : Node2D:
	set(value):
		for coin in _get_coins():
			coin.ring = null
			if !is_in_group("editorLevel"):
				coin.modulate = Color.WHITE
		c_parent = value
		for coin in _get_coins():
			coin.ring = self
			if !is_in_group("editorLevel"):
				coin.modulate = color
@export var color: Color:
	set(value):
		color = value
		if !is_in_group("editorLevel"):
			modulate = color
		for coin in _get_coins():
			coin.modulate = color
@export var timer : Timer
@export var time_given : float
@export var timeSound : AudioStreamPlayer
@export var timeText : Label
@export var hasKey : bool = false
const PITCH_START := 0.5
const PITCH_END := 3.0
var keyOriginalPos := Vector2.ZERO
var coins_grabbed := 0
var keyDone := false
func _ready():
	if Engine.is_editor_hint():
		return
	super._ready()
	timeText.visible = false
	timer.wait_time = time_given
	timer.timeout.connect(clear.bind(false))
	if is_in_group("editorLevel"):
		color = modulate
		_get_coins()
	
func _physics_process(delta):
	if Engine.is_editor_hint():
		return
	if !is_in_group("editorLevel"):
		if c_parent.get_child(0) != null:
			if hasKey && keyOriginalPos == Vector2.ZERO:
				keyOriginalPos = c_parent.get_child(0).position
				c_parent.get_child(0).position.x = -999
	if timeSound.playing:
		timeSound.pitch_scale = lerp(PITCH_END, PITCH_START, timer.time_left/timer.wait_time)
		timeText.text = str(ceili(timer.time_left))
		if coins_grabbed == _get_coins().size() && !hasKey:
			clear(true)
	if !is_in_group("editorLevel"):
		if c_parent.get_child(0) != null:
			if hasKey:
				if c_parent.get_child(0).velocity != Vector2.ZERO && keyDone == false:
					clear(true)
					keyDone = true

func collect(body : Node2D):
	graphic.modulate.a = 0.5
	collision.set_deferred(&"disabled", true)
	if ring_bell:
		collect_sound.play()
	for coin in _get_coins():
		coin.activate()
	if hasKey:
		c_parent.get_child(0).position = keyOriginalPos
	timeSound.play()
	timeText.visible = true
	timer.start()

func clear(win : bool):
	coins_grabbed = 0
	timeSound.stop()
	for coin in _get_coins():
		coin.deactivate()
	if win:
		timer.stop()
		$win.play()
		if score_value > 0:
			timeText.text = tr("GAME_RingPass") + "\n+" + str(score_value) + " " + tr("GAME_RingPoints")
		else:
			timeText.text = tr("GAME_RingPass")
		level.level_bonus += score_value
		$win.finished.connect(remove)
	else:
		$lose.play()
		if hasKey:
			if c_parent.get_child(0) != null:
				c_parent.get_child(0).position.x = -999
		timeText.text = tr("GAME_RingFail")
		if redoable:
			$lose.finished.connect(reset)
		else:
			$lose.finished.connect(remove)

func reset():
	$lose.finished.disconnect(reset)
	graphic.modulate.a = 1.0
	collision.set_deferred(&"disabled", false)
	timeText.visible = false

func remove():
	queue_free()

func _get_coins() -> Array[SmileyCoin]:
	var array: Array[SmileyCoin] = []
	if is_instance_valid(c_parent):
		array.assign(c_parent.get_children().filter(
			func(node):
				return node is SmileyCoin
		))
	else:
		if get_parent() != null:
			for i in get_parent().get_children():
				if i is SmileyCoin && i.modulate == color:
					array.append(i)
	return array
