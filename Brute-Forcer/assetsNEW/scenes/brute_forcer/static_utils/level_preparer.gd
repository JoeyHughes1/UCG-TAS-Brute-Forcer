class_name LevelPreparer
extends Node

## Dictionary from string (level_id) to array of NodePaths (array of paths from that level's node to an animation player) 
static var _animation_players_cache: Dictionary[String, Array] = {}

static func prepare_level(level: Level):
	# Animation Players must use callback mode physics for determinism
	# Caching paths and setting those paths is faster than searching recursively or
	# responding to tree.node_added
	if _animation_players_cache.get(level.ID) == null:
		var players := _find_animation_player_children(level)
		var cache_entry: Array[NodePath] = []
		for player in players:
			cache_entry.append(level.get_path_to(player))
		_animation_players_cache.set(level.ID, cache_entry)
	
	var player_paths: Array[NodePath] = _animation_players_cache.get(level.ID)
	for path in player_paths:
		var player: AnimationPlayer = level.get_node(path)
		player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	

static func _find_animation_player_children(node: Node) -> Array[AnimationPlayer]:
	var found_nodes: Array[AnimationPlayer] = []

	for child in node.get_children():
		# Check if the child matches the desired type
		if child is AnimationPlayer:
			found_nodes.append(child as AnimationPlayer)

		# Recursively search nested children down the tree
		if child.get_child_count() > 0:
			found_nodes.append_array(_find_animation_player_children(child))
		
	return found_nodes
