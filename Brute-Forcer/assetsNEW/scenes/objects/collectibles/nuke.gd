extends Collectible
class_name Nuke

@export var baddie_folder : Node2D
@export var spawner_folder : Node2D

func collect(body : Node2D):
	if get_parent() != null && is_in_group("editorLevel") :
		for i in get_tree().get_nodes_in_group("editorLevel"):
			if i is Baddie:
				i.queue_free()
	if baddie_folder != null:
		for i in baddie_folder.get_children():
			i.queue_free()
	if spawner_folder != null:
		for i : Spawner in spawner_folder.get_children():
			i.spawned_baddies.clear()
	var explosions = load("uid://02pa7j53fwb0").instantiate() as NukeExplosions
	level.add_child(explosions)
	super(body)
