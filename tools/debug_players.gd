extends Node
## Debug: find every node that renders a character rig anywhere in the tree.

func _ready() -> void:
	SaveSystem.set_save_directory_override("user://preview_saves")
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.current_location = "garden"
	GameState.player_position = Vector2(1224, 760)
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await get_tree().create_timer(0.5).timeout
	var found: Array = []
	_scan(game, found)
	print("RIGS FOUND: ", found.size())
	for entry in found:
		print("  ", entry)
	print("HUD children: ", game.hud.get_child_count())
	for c in game.hud.get_children():
		if c is Node2D:
			print("   Node2D in HUD: ", c.name, " at ", c.global_position)
	get_tree().quit(0)

func _scan(node: Node, out: Array) -> void:
	if node is Node2D and node.get_node_or_null("VisualRig") != null:
		out.append("%s (%s) global=%s parent=%s" % [node.name, node.get_class(), node.global_position, node.get_parent().name])
	for child in node.get_children():
		_scan(child, out)
