extends State
var count = 0


func enter(type : int = 0):
	player = $"../.."
	count = 0
	player.hit_dir.visible = false
	player.velocity = Vector2.ZERO
	player.hitbox.set_deferred(&"disabled", true)

func exit():
	pass

func update():
	await get_tree().process_frame
	count += 1
	if count > 60*7:
		player.level.progress.emit(PThru.LEVEL_TRANSITION.NORMAL)
	if count > 120:
		return
	player.global_position = lerp(player.global_position, player.horsegoal.global_position, 0.005)
	if player.sprite.scale > Vector2(0.0005, 0.0005):
		player.sprite.scale -= Vector2(0.0005, 0.0005)
