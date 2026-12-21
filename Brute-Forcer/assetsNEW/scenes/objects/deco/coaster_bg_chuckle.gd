extends Sprite3D


@export var hop_height: float = 20.0
@export var hop_time: float = 0.25
@export var idle_time: float = 1.0


var tween: Tween = null


func _ready() -> void:
	await get_tree().create_timer(randf() * idle_time, false).timeout
	tween = create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_interval(idle_time)
	tween.tween_property(self, ^"offset:y", hop_height, hop_time)
	tween.tween_property(self, ^"offset:y", 0.0, hop_time)


func _enter_tree() -> void:
	if tween:
		tween.kill()
