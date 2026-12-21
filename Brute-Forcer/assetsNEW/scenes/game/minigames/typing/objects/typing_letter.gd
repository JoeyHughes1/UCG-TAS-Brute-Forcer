extends CharacterBody2D
class_name TypingLetter

static var self_scene := preload("uid://b46rpacjx8iqe")

const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

@onready var HP_label := $HP as Label
@onready var char_label := $Letter as Label

var level : TypingLevel

var letter := ""

var health := 1
var speed_value := 0

static func initialize(lvl : TypingLevel, hp : int, speed : int) -> TypingLetter:
	var t := self_scene.instantiate() as TypingLetter
	t.level = lvl
	t.letter = chars[randi() % chars.length()]
	t.health = hp
	t.speed_value = speed
	t.velocity.y = speed
	t.global_position = Vector2(64 * randi_range(0, 7) + 288, t.level.SPAWN_LOCATION)
	return t

func _ready() -> void:
	if health <= 1:
		HP_label.visible = false
	else:
		HP_label.text = str(health)
	char_label.text = str(letter)

func _physics_process(delta: float) -> void:
	if velocity.y >= speed_value:
		velocity.y = speed_value
	else:
		velocity.y += speed_value / 50.5
	move_and_slide()
	if global_position.y >= level.DEATH_LOCATION:
		level.hurt(5)
		queue_free()
