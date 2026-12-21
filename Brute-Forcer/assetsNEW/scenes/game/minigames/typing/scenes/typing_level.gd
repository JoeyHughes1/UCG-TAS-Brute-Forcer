extends MinigameScene
class_name TypingLevel

@export var pilot : Sprite2D
@export var hp_text : Label
@export var diff_text : Label
@export var stat_text : Label
@export var hurt_anim : AnimationPlayer

@onready var letter_folder := $LetterFolder as Node2D
@onready var target_sprite := $TargetSprite as Node2D

const SPAWN_LOCATION := -32
const DEATH_LOCATION := 512

var targeted_letter : TypingLetter = null
var abc_regex := RegEx.create_from_string("^[a-zA-Z0-9]$")

var spawn_timer := 60
var difficulty := 0:
	set(new_value):
		diff_text.text = "Sector: " + str(new_value)
		difficulty = new_value
var health := 100:
	set(new_value):
		hp_text.text = "Shields: " + str(new_value)
		health = new_value

var pilot_timer := 0

func _ready() -> void:
	health = 100
	difficulty = state

func _physics_process(delta: float) -> void:
	if spawn_timer > 0:
		spawn_timer -= 1
	else:
		match difficulty:
			0:
				var t1 : TypingLetter = TypingLetter.initialize(self, randi_range(1, 3), 125)
				letter_folder.add_child.call_deferred(t1)
				spawn_timer = 60
	
	var new_letter : TypingLetter = null
	for i in letter_folder.get_children():
		if new_letter == null or i.global_position.y > new_letter.global_position.y:
			new_letter = i
	targeted_letter = new_letter
	
	if targeted_letter != null:
		target_sprite.position.y = targeted_letter.position.y
	
	if pilot_timer > 0:
		pilot_timer -= 1
	else:
		if pilot.frame != 3:
			pilot.frame = (pilot.frame + 1) % 3
		pilot_timer = randi_range(20, 60)

func _input(event):
	if event is InputEventKey:
		if event.pressed and !event.echo:
			var pressed_character = OS.get_keycode_string(event.keycode)
			if abc_regex.search(pressed_character) != null:
				if targeted_letter != null and pressed_character == targeted_letter.letter:
					targeted_letter.health -= 1
					if targeted_letter.health == 0:
						targeted_letter.queue_free()
					else:
						targeted_letter.velocity.y = -targeted_letter.speed_value
						targeted_letter.letter = targeted_letter.chars[randi() % targeted_letter.chars.length()]
						targeted_letter.char_label.text = str(targeted_letter.letter)
						if targeted_letter.health <= 1:
							targeted_letter.HP_label.visible = false
						else:
							targeted_letter.HP_label.text = str(targeted_letter.health)
				else:
					hurt(1)

func hurt(damage : int):
	health -= damage
	if damage >= 5:
		hurt_anim.stop()
		hurt_anim.play(&"HurtBig")
	else:
		hurt_anim.stop()
		hurt_anim.play(&"Hurt")
	if health <= 0:
		switch.emit(TypingGame.GameScenes.TITLE)
