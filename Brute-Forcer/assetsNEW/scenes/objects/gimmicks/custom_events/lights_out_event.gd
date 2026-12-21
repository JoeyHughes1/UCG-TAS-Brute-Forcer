extends CustomEvent

@export var affected_tiles : TileMapLayer
@export var affected_deco : Array[Node2D]
@export var affected_goal : Goal

func _on_body_entered(body: Node2D) -> void:
	affected_tiles.visible = false
	for i in affected_deco:
		i.visible = false
	level.player.modulate = Color.DIM_GRAY
	for i in level.uncannies.get_children():
		i.modulate = Color.DIM_GRAY
	if affected_goal != null:
		affected_goal.get_node("Flag").modulate = Color.DIM_GRAY
	super(body)
