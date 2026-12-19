extends Node

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("audit_" + str(OS.get_process_id())))
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	for _i in range(6):
		await get_tree().process_frame
	game.hud._close_modal()

	var world: Node2D = game.outdoor_world
	print("=== OUTDOOR WORLD CHILDREN (direct) ===")
	print("world y_sort=", world.y_sort_enabled, " z=", world.z_index)
	for child in world.get_children():
		_dump(world, child, 1)

	print("=== INTERACTABLES ===")
	for o in game.world_objects:
		var vis = o.get("visual")
		var vpos := Vector2.ZERO
		if is_instance_valid(vis):
			vpos = vis.position if vis is Node2D else Vector2.ZERO
		print("  ", o.get("kind"), " id=", o.get("id"), " pos=", o.get("position"), " visual_pos=", vpos, " visual_type=", (vis.get_class() if is_instance_valid(vis) else "null"))

	# HUD CanvasLayers
	print("=== CANVAS LAYERS ===")
	for c in game.get_children():
		if c is CanvasLayer:
			print("  CanvasLayer name=", c.name, " layer=", c.layer)

	# Station sign type & parenting
	var station = null
	for o in game.world_objects:
		if str(o.get("kind", "")) == "water_barrel":
			station = o.get("visual")
	if is_instance_valid(station):
		print("=== STATION ANCHOR ===", station.name, " y_sort=", station.y_sort_enabled, " pos=", station.position)
		for ch in station.get_children():
			var z = ch.z_index if ch is CanvasItem else 0
			print("   child ", ch.name, " type=", ch.get_class(), " z=", z, " pos=", (ch.position if ch is Node2D else "n/a"))

	print("AUDIT_DONE")
	get_tree().quit(0)

func _dump(parent: Node, node: Node, depth: int) -> void:
	var pad := "  ".repeat(depth)
	var z := 0
	var pos := Vector2.ZERO
	var ys := false
	if node is Node2D:
		z = (node as Node2D).z_index
		pos = (node as Node2D).position
		ys = (node as Node2D).y_sort_enabled
	if node is Node2D:
		print(pad, node.name, " [", node.get_class(), "] z=", z, " pos=", pos, " y_sort=", ys, " children=", node.get_child_count())
