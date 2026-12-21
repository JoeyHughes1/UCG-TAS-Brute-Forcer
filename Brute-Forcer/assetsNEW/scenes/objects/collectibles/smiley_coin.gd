extends Collectible
class_name SmileyCoin

@export var ring : Collectible

@onready var newPopup = preload("res://assetsNEW/scenes/objects/misc/score_popup.tscn")

func _ready():
	if ring == null:
		for i in get_parent().get_children():
			if i is SmileyRing && i.color == modulate:
				ring = i
	deactivate()
	body_entered.connect(collect)

func collect(body : Node2D):
	is_collected = true
	if ring == null:
		for i in get_parent().get_children():
			if i is SmileyRing && i.color == modulate:
				ring = i
	if ring == null:
		var p := newPopup.instantiate()
		p.object = p
		add_child(p)
		p.scoreText.text = "I don't have a ring."
		p.popup()
		return
	collect_sound.pitch_scale = 1.0 + (ring.coins_grabbed * 0.05)
	collect_sound.play()
	ring.coins_grabbed += 1
	var p := newPopup.instantiate()
	p.object = p
	add_child(p)
	p.scoreText.text = str(ring.coins_grabbed)
	p.popup()
	deactivate()

func activate():
	graphic.visible = true
	collision.set_deferred(&"disabled", false)

func deactivate():
	graphic.visible = false
	collision.set_deferred(&"disabled", true)
