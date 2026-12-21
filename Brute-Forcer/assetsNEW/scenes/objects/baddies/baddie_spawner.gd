extends Collectible
class_name Spawner

@export var enemy_folder : Node2D

@export var enemy_to_spawn : PackedScene
@export var spawn_rate : int
@export var spawn_countdown : int
@export var max_baddies : int = 0

@export var b_direction := Vector2.ZERO
@export var b_speed : int
@export var b_score_value := 0
@export var b_rotate : float
@export var b_target : Player
@export var b_ignorey_caronly : bool
@export var colorful : bool = false
var colors := [Color.REBECCA_PURPLE,Color.RED,Color.GREEN,Color.YELLOW,Color.AQUA,Color.BLUE,Color.LIME]

var spawned_baddies : Array[Baddie] = []


var dirx = 0
var diry = 0

var eEnemy = 0
var editorEnemies = {
	CAR = 0,
	SKULL = 1,
	CHUCKLE = 2
}

func  _ready() -> void:
	if level == null and owner is Level:
		level = owner
	if enemy_folder == null:
		enemy_folder = get_parent()
	if b_target == null:
		for i in get_parent().get_children():
			if i is Player:
				b_target = i
	if enemy_to_spawn != null:
		eEnemy = -1
	if eEnemy != -1:
		if eEnemy == editorEnemies.CAR:
			enemy_to_spawn = load("res://assetsNEW/scenes/objects/baddies/car.tscn")
		elif eEnemy == editorEnemies.SKULL:
			enemy_to_spawn = load("res://assetsNEW/scenes/objects/baddies/skull.tscn")
		elif eEnemy == editorEnemies.CHUCKLE:
			enemy_to_spawn = load("res://assetsNEW/scenes/objects/baddies/chuckle.tscn")
	if dirx != 0:
		b_direction.x = dirx
	if diry != 0:
		b_direction.y = diry

func _physics_process(delta):
	spawn_countdown -= 1
	if spawn_countdown <= 0 and spawned_baddies.size() < max_baddies and graphic.visible:
		var c := enemy_to_spawn.instantiate() as Baddie
		c.level = level
		c.direction = b_direction
		c.speed = b_speed
		c.score_value = b_score_value
		c.rotate = b_rotate
		c.target = b_target
		if b_ignorey_caronly:
			c.ignorey = true
		c.global_position = global_position
		spawned_baddies.append(c)
		c.on_death.connect(spawned_baddies.erase.bind(c))
		enemy_folder.add_child(c)
		if colorful:
			c.modulate = Color.WHITE - colors.pick_random() * 0.35
			c.modulate.a = 1.0
		if is_in_group("editorLevel"):
			c.add_to_group("editorLevel")
		$Door.play("Open")
		spawn_countdown = spawn_rate
