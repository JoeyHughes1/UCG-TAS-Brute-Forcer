extends Area2D
class_name MeowlEgg

static var self_scene = preload("uid://c5xm31lbqwpx0")

var level : MeowlLevel
var player : PlayerMeowl

var x_values := [608, 640, 672, 704, 736]
var y_range := Vector2(32, 352)
var time_spacing := 0.5

var meowlings : Array[Meowling] = []

static func initialize(pos : Vector2, lvl : MeowlLevel, p : PlayerMeowl) -> MeowlEgg:
	var m_egg := self_scene.instantiate() as MeowlEgg
	m_egg.global_position = pos
	m_egg.level = lvl
	m_egg.player = p
	return m_egg

func _ready() -> void:
	x_values.shuffle()

func spawn_meowlings():
	for i in x_values.size():
		var e : Meowling = Meowling.initialize($AnimatedSprite2D.global_position, Vector2(x_values[i], randf_range(y_range.x, y_range.y)), player, float(i + 1) * time_spacing)
		level.hazard_folder.add_child.call_deferred(e)

#Switched to queue free on sound finished, so the sound could finish.
#func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	#if anim_name == &"EggFall":
		#queue_free()




func _on_sfx_explode_finished():
	queue_free()
