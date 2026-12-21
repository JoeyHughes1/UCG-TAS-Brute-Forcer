extends Node
class_name MovingGoal

@export var goal : Goal
@export var face : AnimatedSprite2D
@export var legs : AnimatedSprite2D
@export var animator : AnimationPlayer

func _ready():
	goal.body_entered.connect(do_cry)
	animator.animation_finished.connect(do_laugh)
	if Master.isWoke:
		var pronoun = Label.new()
		pronoun.position.y = -48
		pronoun.size.x = 128
		pronoun.position.x = -64
		pronoun.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var th = Theme.new()
		pronoun.add_theme_font_override(&"font", load("uid://bb152qtgi78wm"))
		pronoun.add_theme_constant_override(&"outline_size", 7)
		pronoun.theme = th
		pronoun.text = ["They","He","She","It"].pick_random() + "/" + ["Them","Him","Her","Its"].pick_random()
		face.add_child(pronoun)

func do_laugh(anim_name : StringName):
	face.play(&"Laugh")
	legs.stop()
	$run.stop()
	$laugh.play()

func do_cry(body : Node2D):
	if body is Player:
		animator.speed_scale = 0.0
		face.play(&"Cry")
		legs.stop()
	$run.stop()
	$laugh.stop()
	$cry.play()


func _on_secret_key_trigger_body_entered(body: Node2D) -> void:
	do_cry(body)
