extends Marker2D

var pit = preload("uid://cgdknmecs0tcj")

func _ready():
	modulate = Color.from_hsv(randf_range(0.0, 1.0), 0.5, 1.0, 0.75)

func _physics_process(delta):
	pass

func pitfall():
	$Sounds/sfxDestroy.play()
	$Sounds/sfxDestroy2.play()
	$AnimatedSprite2D.play()

func _on_animated_sprite_2d_animation_finished():
	var p = pit.instantiate()
	p.global_position = global_position
	get_parent().get_parent().get_node("MotosPit").add_child(p)
	var grid = get_parent().get_parent().get_node("Grid") as TileMapLayer
	var cell = grid.local_to_map(grid.to_local(global_position))
	grid.set_cell(cell, -1)
	queue_free()
