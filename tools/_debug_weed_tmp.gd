extends Node
## Physics reachability check for every fixed weed after moving north_weeds.

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("weed_dbg8_" + str(OS.get_process_id())))
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.unlocked_tools.append("garden_shovel")
	GameState.inventory["garden_shovel"] = 1
	GameState.selected_tool = "garden_shovel"
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await get_tree().create_timer(0.6).timeout
	game.hud._close_modal()
	var space: PhysicsDirectSpaceState2D = game.get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = 12.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 0xFFFFFFFF
	query.collide_with_bodies = true
	query.collide_with_areas = true
	for w in game.world_objects:
		if str(w.get("kind", "")) != "weed":
			continue
		var pos: Vector2 = w.position
		var best := -1.0
		for r in [20.0, 28.0, 36.0, 44.0, 52.0, 60.0, 68.0, 72.0]:
			for k in range(24):
				var ang := TAU * float(k) / 24.0
				var pt: Vector2 = pos + Vector2(cos(ang), sin(ang)) * float(r)
				query.transform = Transform2D(0.0, pt)
				if not space.intersect_shape(query, 4).is_empty():
					continue
				var nn: Dictionary = game._nearest_world_object(pt)
				if str(nn.get("kind", "")) == "weed" and str(nn.get("id", "")) == str(w.get("id", "")):
					best = float(r)
					break
			if best > 0.0:
				break
		print("WEED ", w.get("id"), " at ", pos, " nearest_free_shovel_spot_dist=", best)
	game.free()
	await get_tree().process_frame
	AudioManager.music_player.stop(); AudioManager.sfx_player.stop()
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0)
