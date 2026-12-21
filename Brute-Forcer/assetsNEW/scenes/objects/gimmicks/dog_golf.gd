extends CharacterBody2D
class_name Dog

var winner := false

@export var speed : int
@export var direction : Vector2
@export var level : Level
@export var bounce_off_player: bool = true

var dirx = 0
var diry = 0

@onready var sprite := $Sprite2D
@onready var hitbox := $CollisionShape2D
@onready var sfxWallBump := $Sounds/WallBump

var goal : DogGoal = null

func _ready():
	if dirx != 0: #editor stuff
		direction.x = dirx
	if diry != 0: 
		direction.y = diry #
	if level == null and owner is Level:
		level = owner
	if get_parent() is Level and level == null:
		level = get_parent()
	velocity = speed * direction.normalized()
	sprite.modulate = level.level_shade
	if Master.isWoke:
		var pronoun = Label.new()
		pronoun.position.y = -36
		pronoun.size.x = 128
		pronoun.position.x = -64
		pronoun.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var th = Theme.new()
		pronoun.add_theme_font_override(&"font", load("uid://bb152qtgi78wm"))
		pronoun.add_theme_constant_override(&"outline_size", 7)
		pronoun.theme = th
		pronoun.text = ["They","He","She","It"].pick_random() + "/" + ["Them","Him","Her","Its"].pick_random()
		if randi_range(0,10) == 10:
			pronoun.text = "Any"
		if randi_range(0,10) == 10:
			pronoun.text = "Ask!"
		add_child(pronoun)

func _physics_process(delta):
	if winner:
		velocity = Vector2.ZERO
		global_position = lerp(global_position, goal.global_position, 0.05)
		if sprite.scale > Vector2(0.001, 0.001):
			sprite.scale -= Vector2(0.001, 0.001)
	
	var collision_info = move_and_collide(velocity * delta * scale)
	if collision_info:
		velocity = velocity.bounce(collision_info.get_normal())
		if collision_info.get_collider() is Baddie:
			collision_info.get_collider().death()
			sfxWallBump.play()
		elif collision_info.get_collider() is Block:
			collision_info.get_collider().hit(self)
			sfxWallBump.play()
		else:
			sfxWallBump.play()
		
		var dog = collision_info.get_collider() as Dog
		if dog and dog.bounce_off_player:
			var angle = snappedf(global_position.angle_to_point(dog.global_position), PI / 4.0)
			dog.velocity = Vector2.from_angle(angle) * dog.velocity.length()

# Brute-forcer-added helpers

## Returns distance to the goal at the given path in the level
func dist_to_goal(path: String) -> float:
	var goal := level.get_dog_goal(path)
	if goal == null:
		return NAN
	
	return (global_position - goal.global_position).length()

func dist_to(x: float, y: float) -> float:
	return (global_position - Vector2(x, y)).length()
